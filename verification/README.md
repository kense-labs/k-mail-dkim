# 有限域契约验证

- 实现提交 `41f1d603fea7eb98928b3706d386e4ad0c61b3d0`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 6376 DKIM 签名校验：验证版本 v=1、算法白名单（rsa-sha256/ed25519-sha256）、正文摘要匹配、签名有效期与密钥有效位。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 2 个，为假的有 22 个。
- 输入边界为算法、正文摘要匹配、过期时间 x= 与密码学验签结果组合。
- 契约文件 SHA-256 为 `87df9e5830dcec15cc1837ebcfdee538c4aa6e52cd49bb3604b522f29f7f6c6a`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `exp_sec > 0 && now_sec >= exp_sec` 改为 `exp_sec > 0 && now_sec > exp_sec` 后，第 11 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
