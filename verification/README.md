# 有限域契约验证

- 实现提交 `dd88294a1e5b663b7b42083424d1be1060d9e76a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 6350 vCard 联系人解析，强制校验 BEGIN:VCARD / END:VCARD 包裹、VERSION (3.0/4.0) 与必填 FN 字段，提取 EMAIL/TEL。
- [独立判据及枚举](model.k) 生成 26 个观察值，期望为真的有 6 个，为假的有 20 个。
- 输入边界为覆盖起止标记、版本号、必填 FN 缺失与可选 EMAIL 共 32 组样本。
- 契约文件 SHA-256 为 `a43554b1e5057db47244e58fb1d6213f513c097bacb27c7d3d8bb92291dded95`。

## 结果

```text
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if fn_s < 0 {` 改为 `if fn_s < 0 || fn_e > fn_s {` 后，第 14 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
