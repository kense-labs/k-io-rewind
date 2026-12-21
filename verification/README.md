# 有限域契约验证

- 实现提交 `757809f4dfa48259ae4d82bef643b182de9d8c3c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有限回退流，维护固定大小的历史环形窗口，支持按步回退并按原字节顺序重读，超窗回退时保持读取位置不变。
- [独立判据及枚举](model.k) 生成 108 个观察值，期望为真的有 44 个，为假的有 64 个。
- 输入边界为历史窗口 1..4、已读字节数 0..6、回退步数 -1..5，验证可回退上界、原字节重读一致性与失败不改游标。
- 契约文件 SHA-256 为 `3c85d4068e247fc8e18dbb56203fa52536a9fb789b9e0618ffd0a3d75a3501b1`。

## 结果

```text
states: 215 generated, 108 distinct, 0 left on queue, depth 2
actions (times enabled): Done=107 Evaluate=107
VERDICT: PASS
states: 217 generated, 109 distinct, 0 left on queue, depth 2
actions (times enabled): Done=108 Evaluate=108
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if steps > avail` 改为 `if steps >= avail` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
