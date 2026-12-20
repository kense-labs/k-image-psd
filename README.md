# k-image-psd

K1414 · 分层图片读取 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K Adobe PSD/PSB (8BPS) 26 字节头与图层记录校验器，验证版本(1/2)、通道数(1..56)、位深(1/8/16/32)及可见图层统计。

## 架构与安装

根门面 [`image_psd.k`](image_psd.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import image_psd;`：

```sh
k add kense-labs/k-image-psd --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](image_psd.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：版本、位深、通道数与图层可见性掩码共 32 组 PSD 验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
