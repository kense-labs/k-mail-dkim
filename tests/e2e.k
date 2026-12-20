import std;
import mail_dkim from "..";

fn main() {
    // 01: valid rsa-sha256 & ed25519-sha256 verification
    let bh = mail_dkim::hash_body("hello mail");
    let r1 = mail_dkim::verify_mail(1, "rsa-sha256", "kense.dev", "s1", "hello mail", bh, true, 100, 200);
    assert(r1.ok && r1.verified);

    // 02: diagnostics for rsa-sha1 rejected, expired, body hash mismatch
    let e1 = mail_dkim::verify_mail(1, "rsa-sha1", "kense.dev", "s1", "hello mail", bh, true, 100, 200);
    assert(!e1.ok && e1.rc == 1 && mail_dkim::dkim_diagnostic(e1.rc) == "invalid_dkim_version_or_alg");
    let e2 = mail_dkim::verify_mail(1, "rsa-sha256", "kense.dev", "s1", "hello mail", bh, true, 200, 200);
    assert(!e2.ok && e2.rc == 3 && mail_dkim::dkim_diagnostic(e2.rc) == "dkim_signature_expired");
    let e3 = mail_dkim::verify_mail(1, "rsa-sha256", "kense.dev", "s1", "tampered", bh, true, 100, 200);
    assert(!e3.ok && e3.rc == 4 && mail_dkim::dkim_diagnostic(e3.rc) == "dkim_body_hash_or_sig_failed");

    // 03: no-expiry signature (exp_sec=0) passes
    let r2 = mail_dkim::verify_mail(1, "ed25519-sha256", "kense.dev", "k1", "hello mail", bh, true, 999, 0);
    assert(r2.ok && r2.verified);
    // diagnostic coverage
    assert(mail_dkim::dkim_diagnostic(0) == "ok");
    assert(mail_dkim::dkim_diagnostic(1) == "invalid_dkim_version_or_alg");
    assert(mail_dkim::dkim_diagnostic(2) == "missing_domain_or_selector");
    assert(mail_dkim::dkim_diagnostic(3) == "dkim_signature_expired");
    assert(mail_dkim::dkim_diagnostic(4) == "dkim_body_hash_or_sig_failed");
    assert(mail_dkim::dkim_diagnostic(99) == "unknown_dkim_error");
    assert(mail_dkim::dkim_diagnostic(-1) == "unknown_dkim_error");
    // edge coverage
    let e4 = mail_dkim::verify_mail(1, "rsa-sha256", "", "s1", "hello mail", bh, true, 100, 200);
    assert(!e4.ok && e4.rc == 2 && mail_dkim::dkim_diagnostic(e4.rc) == "missing_domain_or_selector");
    print("E2E OK");
}
