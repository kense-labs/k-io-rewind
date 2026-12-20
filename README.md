# k-io-rewind

K0015 · 有限回退 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有限回退流，维护固定大小的历史环形窗口，支持按步回退并按原字节顺序重读，超窗回退时保持读取位置不变。

## 架构与安装

根门面 [`io_rewind.k`](io_rewind.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_rewind;`：

```sh
k add kense-labs/k-io-rewind --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_rewind.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：历史窗口 1..4、已读字节数 0..6、回退步数 -1..5，验证可回退上界、原字节重读一致性与失败不改游标。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
