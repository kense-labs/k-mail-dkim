import std;
import mail_dkim from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let algs = ["rsa-sha256", "rsa-sha1"];
    let nows = [100, 199, 200];
    let bh = mail_dkim::hash_body("msg");
    for ai in 2 {
        for ni in 3 {
            for bh_ok in 2 {
                for sig_ok in 2 {
                    let h = if bh_ok == 1 { bh } else { bh ^ 1 };
                    let r = mail_dkim::verify_mail(1, algs[ai], "k.io", "s1", "msg", h, sig_ok == 1, nows[ni], 200);
                    let exp = ai == 0 && nows[ni] < 200 && bh_ok == 1 && sig_ok == 1;
                    let post = if exp { r.rc == 0 && r.verified } else { r.rc != 0 && !r.verified };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
