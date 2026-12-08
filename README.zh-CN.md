# 一维周期输运的形式规格与验证

本仓库以 Lean 4 形式化一维周期输运的单步更新，研究数值测试与形式证明能否识别输运速度、周期索引和形状性质的实现错误。[English README](README.md) · [数学规格](docs/specification.md) · [实验方法](docs/methods.md)

问题定义在单位周期区间的均匀网格上，格点数至少为 3，速度为正常数，库朗数为 [0, 1] 内的有理数。共同规格包括质量守恒、保持常量与正确的单步输运。单步输运要求对所有状态和格点使用同一组线性三点系数，且有符号一阶矩等于库朗数。非负性、离散极值原理及周期总变差不增按各实现的事前声明验收。

在 12 个独立留出实现中，三组常规测试合并检出全部 8 个错误实现和 15 项违例，4 个合法实现均未被误拒。固定算例单独漏过 H12 的带符号分支。Lean 对 48 项成立声明给出全域证明，对 15 项违例给出否定证明，另有 9 项不适用。经验收敛与相位诊断单列，结果关系仅在本留出集和指定输入域内成立。[详细结果与局限](docs/results.md) · [逐项结果与反例](experiments/holdout/results/claims.md)

发行版固定 Lean 4.19.0 和 mathlib 提交。按复现说明准备依赖后，在仓库根运行 `bash scripts/reproduce.sh`。脚本从空目录编译项目模块，重放固定、随机和多网格试验，核对公理报告，并用独立参考标签重算得分。[复现与证据格式](docs/reproduction.md) · [版本与独立核验](docs/verification.md)

## 版本、复现与许可

按[正式发行版](https://github.com/chenyl-cloud/verified-transport-spec/releases/tag/v1.0.2)引用，并查阅[复现说明](docs/reproduction.md)和[代码与数据许可](NOTICE.md)。
