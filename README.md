# qi-pkg (`qipkg`)

纯奇语（Qi）编写的奇语包管理命令行客户端，对接官方包注册中心 [pkg.qilang.org](https://pkg.qilang.org)。

从 `tar.gz` 打包解包（支持 GNU 长文件名扩展以兼容 UTF-8 中文路径）、FIPS 180-4 SHA-256 校验、`qi.toml` / `qi.lock` 读写到注册中心 HTTP 协议交互，全部由奇语源码自举实现，并与编译器内置的 `qi 包` 命令保持包体、锁文件与安装标记完全互通。

## 安装与编译

随 [qi 发行版](https://github.com/qilang-project/qi/releases/latest)（macOS / Linux）自动附带 `qipkg` 二进制；也可从源码编译：

```bash
qi compile 命令行/主程序.qi -o ~/bin/qipkg
```

## 常用命令

```bash
qipkg 安装                 # 按当前目录 qi.toml [依赖] 安装全部包（含传递依赖）并更新 qi.lock
qipkg 添加 Graph           # 将最新版本写入 qi.toml [依赖] 并安装
qipkg 添加 海龟 0.1.0      # 安装指定版本
qipkg 搜索 存储            # 按名称或描述搜索注册中心包
qipkg 列出                 # 树状列出当前项目已安装的依赖包
qipkg 发布 --只打包        # 本地打包并输出字节数与 SHA-256（不上传）
qipkg 发布                 # 发布当前包到注册中心（需设置 QI_REGISTRY_TOKEN）
```

支持 `-v` 参数输出详细校验和与打包排除列表。

### 环境变量

| 变量名 | 默认值 | 说明 |
| --- | --- | --- |
| `QI_REGISTRY` | `https://pkg.qilang.org` | 注册中心地址，可指向自建 `qi-registry` |
| `QI_REGISTRY_TOKEN` | 空 | 发布包所需的鉴权 Token |

## 依赖布局与完整性保障

- **嵌套安装目录**：顶层依赖安装在 `./qi_packages/<别名>/`，传递依赖安装在对应依赖包自己的 `qi_packages/` 下，与编译器解析规则保持一致，且天然避免多版本冲突。
- **确定性打包与校验**：归档按路径排序、时间戳/UID/GID 归零，确保同一目录重复打包产出相同 SHA-256。
- **防篡改锁文件**：下载后强制校验 SHA-256；若 `qi.lock` 中锁定的哈希与注册中心返回值冲突，客户端会直接中止安装并报错。
- **路径穿越防护**：解包阶段严格拦截绝对路径、`..`、反斜杠与 Windows 盘符路径，采用同级临时目录原子重命名替换。
- **与 `qi 包` 互通**：`qipkg` 与编译器内建的 `qi 包` 读写同一份 `qi.lock` 与 `.qi_registry.toml`，可随时混用。

## 项目结构

```text
qi-pkg/
├── qi.toml              # 包清单（名称 = "Pkg"）
├── Pkg.qi               # 公共模块聚合入口
├── 哈希.qi              # SHA-256 实现（FIPS 180-4）
├── 归档.qi              # GNU tar + gzip 归档读写与安全路径检查
├── 清单.qi              # qi.toml / qi.lock / 安装标记解析
├── 注册中心.qi          # 注册中心 HTTP 客户端接口
├── 安装.qi              # 下载、哈希校验、原子解压与传递依赖解析
├── 命令行/主程序.qi     # qipkg CLI 入口
└── 测试/                # 单元测试、进程内假注册中心与端到端测试
```

## 运行测试

所有测试均已迁移至原生 `qi test`（使用进程内假注册中心，不访问线上服务）：

```bash
qi test
```

## 许可证

[MITNC-1.0 (MIT + NO CLAUDE License)](LICENSE)
