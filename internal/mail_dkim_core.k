namespace mail_dkim_core;
import std;

inline fn valid_alg(a: const u8[:]) -> bool {
    return a == "rsa-sha256" || a == "ed25519-sha256";
}

inline fn body_digest(body: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in body.len { h = (h ^ (body[i] as u64)) * 1099511628211; }
    return h;
}
