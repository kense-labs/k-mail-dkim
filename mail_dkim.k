namespace mail_dkim;
import std;
import .internal.mail_dkim_core;

struct DkimResult {
    ok:       bool = false,
    rc:       i64  = 0,
    verified: bool = false,
}

inline fn dkim_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_dkim_version_or_alg"; }
    if rc == 2 { return "missing_domain_or_selector"; }
    if rc == 3 { return "dkim_signature_expired"; }
    if rc == 4 { return "dkim_body_hash_or_sig_failed"; }
    return "unknown_dkim_error";
}

inline fn hash_body(body: const u8[:]) -> u64 {
    return mail_dkim_core::body_digest(body);
}

inline fn verify_mail(
    version:    i64,
    alg:        const u8[:],
    domain:     const u8[:],
    selector:   const u8[:],
    body:       const u8[:],
    claimed_bh: u64,
    sig_valid:  bool,
    now_sec:    i64,
    exp_sec:    i64,
) -> DkimResult {
    if version != 1 || !mail_dkim_core::valid_alg(alg) {
        return DkimResult { ok: false, rc: 1, verified: false };
    }
    if domain.len == 0 || selector.len == 0 {
        return DkimResult { ok: false, rc: 2, verified: false };
    }
    if exp_sec > 0 && now_sec >= exp_sec {
        return DkimResult { ok: false, rc: 3, verified: false };
    }
    if mail_dkim_core::body_digest(body) != claimed_bh || !sig_valid {
        return DkimResult { ok: false, rc: 4, verified: false };
    }
    return DkimResult { ok: true, rc: 0, verified: true };
}
