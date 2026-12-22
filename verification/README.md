# 有限域契约验证

- 实现提交 `8e53761db1463c52e1a2b65478d757f7c1756059`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有限回退流，维护固定大小的历史环形窗口，支持按步回退并按原字节顺序重读，超窗回退时保持读取位置不变。
- [独立判据及枚举](model.k) 生成 116 个观察值，期望为真的有 49 个，为假的有 67 个。
- 输入边界为历史窗口 1..4、已读字节数 0..6、回退步数 -1..5，验证可回退上界、原字节重读一致性与失败不改游标。
- 契约文件 SHA-256 为 `0246a54e353907863d1cfdabc3defa08eea8d9885c8c517fd4ff22f0e48c24e2`。

## 结果

```text
states: 231 generated, 116 distinct, 0 left on queue, depth 2
actions (times enabled): Done=115 Evaluate=115
VERDICT: PASS
states: 233 generated, 117 distinct, 0 left on queue, depth 2
actions (times enabled): Done=116 Evaluate=116
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if steps > avail` 改为 `if steps >= avail` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
