# k-mail-dkim

K0527 · 邮件签名验证 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 6376 DKIM 签名校验：验证版本 v=1、算法白名单（rsa-sha256/ed25519-sha256）、正文摘要匹配、签名有效期与密钥有效位。

## 架构与安装

根门面 [`mail_dkim.k`](mail_dkim.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mail_dkim;`：

```sh
k add kense-labs/k-mail-dkim --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mail_dkim.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：算法、正文摘要匹配、过期时间 x= 与密码学验签结果组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
