# k-format-vcard

K0352 · 联系人交换 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 6350 vCard 联系人解析，强制校验 BEGIN:VCARD / END:VCARD 包裹、VERSION (3.0/4.0) 与必填 FN 字段，提取 EMAIL/TEL。

## 架构与安装

根门面 [`format_vcard.k`](format_vcard.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_vcard;`：

```sh
k add kense-labs/k-format-vcard --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_vcard.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖起止标记、版本号、必填 FN 缺失与可选 EMAIL 共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
