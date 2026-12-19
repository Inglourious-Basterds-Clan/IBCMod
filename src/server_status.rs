//! Minimal Steam A2S_INFO client used to show the IBC server status in the main menu.
//!
//! Arma 3 dedicated servers answer A2S queries on their Steam query port
//! (by default game port + 1, e.g. 2303). No extra server-side software is needed.
//! Protocol: https://developer.valvesoftware.com/wiki/Server_queries#A2S_INFO

use std::net::{SocketAddr, ToSocketAddrs, UdpSocket};
use std::time::Duration;

const HEADER: [u8; 4] = [0xFF; 4];
const A2S_INFO: u8 = 0x54;
const S2C_CHALLENGE: u8 = 0x41;
const S2A_INFO: u8 = 0x49;
const QUERY: &[u8] = b"Source Engine Query\0";
const TIMEOUT: Duration = Duration::from_secs(3);

#[derive(Debug, PartialEq)]
pub struct ServerInfo {
    pub name: String,
    pub map: String,
    pub mission: String,
    pub players: u8,
    pub max_players: u8,
    /// Arma 3 server state from the `s` keyword tag, `None` when not present.
    /// 0 none, 1 selecting mission, 2 editing, 3 assigning roles, 4 sending mission,
    /// 5 loading, 6 briefing, 7 playing, 8 debriefing, 9 mission aborted.
    pub state: Option<u8>,
}

impl ServerInfo {
    /// Flat list that is sent to SQF: `["Online", state, mission, players, maxPlayers, map, name]`.
    pub fn to_list(&self) -> Vec<String> {
        vec![
            "Online".to_string(),
            self.state.map_or_else(|| "-1".to_string(), |s| s.to_string()),
            self.mission.clone(),
            self.players.to_string(),
            self.max_players.to_string(),
            self.map.clone(),
            self.name.clone(),
        ]
    }
}

pub fn query(host: &str, port: u16) -> Result<ServerInfo, String> {
    let addr: SocketAddr = (host, port)
        .to_socket_addrs()
        .map_err(|e| format!("could not resolve {host}: {e}"))?
        .next()
        .ok_or_else(|| format!("could not resolve {host}"))?;

    let bind = if addr.is_ipv4() { "0.0.0.0:0" } else { "[::]:0" };
    let socket = UdpSocket::bind(bind).map_err(|e| e.to_string())?;
    socket.set_read_timeout(Some(TIMEOUT)).map_err(|e| e.to_string())?;
    socket.set_write_timeout(Some(TIMEOUT)).map_err(|e| e.to_string())?;

    let mut request = Vec::with_capacity(29);
    request.extend_from_slice(&HEADER);
    request.push(A2S_INFO);
    request.extend_from_slice(QUERY);
    let base_len = request.len();

    let mut buf = [0u8; 1400];
    // Newer servers answer the first request with a challenge that has to be echoed back.
    for _ in 0..3 {
        socket.send_to(&request, addr).map_err(|e| e.to_string())?;
        let (len, _) = socket
            .recv_from(&mut buf)
            .map_err(|e| format!("no response: {e}"))?;
        let data = &buf[..len];

        if len < 5 || data[..4] != HEADER {
            return Err("invalid response".to_string());
        }

        match data[4] {
            S2C_CHALLENGE if len >= 9 => {
                request.truncate(base_len);
                request.extend_from_slice(&data[5..9]);
            }
            S2A_INFO => return parse_info(&data[5..]),
            other => return Err(format!("unexpected response type 0x{other:02X}")),
        }
    }

    Err("server kept answering with challenges".to_string())
}

struct Reader<'a> {
    data: &'a [u8],
    pos: usize,
}

impl<'a> Reader<'a> {
    fn take(&mut self, n: usize) -> Result<&'a [u8], String> {
        let end = self.pos + n;
        if end > self.data.len() {
            return Err("truncated response".to_string());
        }
        let slice = &self.data[self.pos..end];
        self.pos = end;
        Ok(slice)
    }

    fn u8(&mut self) -> Result<u8, String> {
        Ok(self.take(1)?[0])
    }

    fn skip(&mut self, n: usize) -> Result<(), String> {
        self.take(n).map(|_| ())
    }

    fn string(&mut self) -> Result<String, String> {
        let rest = &self.data[self.pos..];
        let len = rest
            .iter()
            .position(|&b| b == 0)
            .ok_or_else(|| "unterminated string".to_string())?;
        let s = String::from_utf8_lossy(&rest[..len]).into_owned();
        self.pos += len + 1;
        Ok(s)
    }

    fn is_empty(&self) -> bool {
        self.pos >= self.data.len()
    }
}

fn parse_info(data: &[u8]) -> Result<ServerInfo, String> {
    let mut r = Reader { data, pos: 0 };

    r.skip(1)?; // protocol
    let name = r.string()?;
    let map = r.string()?;
    r.string()?; // folder
    let mission = r.string()?; // "game" field, Arma 3 puts the mission name here
    r.skip(2)?; // app id
    let players = r.u8()?;
    let max_players = r.u8()?;
    r.skip(5)?; // bots, server type, environment, visibility, VAC
    r.string()?; // version

    let mut state = None;
    if !r.is_empty() {
        let edf = r.u8()?;
        if edf & 0x80 != 0 {
            r.skip(2)?; // game port
        }
        if edf & 0x10 != 0 {
            r.skip(8)?; // steam id
        }
        if edf & 0x40 != 0 {
            r.skip(2)?; // SourceTV port
            r.string()?; // SourceTV name
        }
        if edf & 0x20 != 0 {
            state = parse_state(&r.string()?);
        }
    }

    Ok(ServerInfo {
        name,
        map,
        mission,
        players,
        max_players,
        state,
    })
}

/// Arma 3 keywords look like `bf,r210,n0,s7,i1,mf,...` - `s<number>` is the server state.
fn parse_state(keywords: &str) -> Option<u8> {
    keywords
        .split(',')
        .filter_map(|tag| tag.strip_prefix('s'))
        .find_map(|value| value.parse::<u8>().ok())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_state_tag() {
        assert_eq!(parse_state("bf,r210,n0,s7,i1,mf,lf"), Some(7));
        assert_eq!(parse_state("bf,r210"), None);
    }

    #[test]
    fn parses_info_packet() {
        let mut p = vec![17u8];
        p.extend_from_slice(b"IBC Server\0Altis\0Arma3\0Op Test\0");
        p.extend_from_slice(&107410u32.to_le_bytes()[..2]);
        p.extend_from_slice(&[12, 64, 0, b'd', b'w', 0, 0]);
        p.extend_from_slice(b"2.18.152405\0");
        p.push(0x80 | 0x20);
        p.extend_from_slice(&2302u16.to_le_bytes());
        p.extend_from_slice(b"bf,r218,n0,s7,i1\0");

        let info = parse_info(&p).unwrap();
        assert_eq!(info.name, "IBC Server");
        assert_eq!(info.map, "Altis");
        assert_eq!(info.mission, "Op Test");
        assert_eq!(info.players, 12);
        assert_eq!(info.max_players, 64);
        assert_eq!(info.state, Some(7));
    }
}
