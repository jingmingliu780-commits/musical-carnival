# 一维热传导模型：高温作业专用服设计

本仓库给出 A 题“高温作业专用服设计”的一维多层热传导 MATLAB 求解框架。模型将专用服 I、II、III 层、空气间隙 IV 层以及皮肤侧等效边界离散为一维非稳态热传导问题，可用于计算皮肤外侧温度随时间的变化，并支持通过扫描 II 层、IV 层厚度辅助服装参数设计。

## 数学模型

设从外界到皮肤方向为 `x` 轴，各层材料满足非稳态导热方程：

```math
\rho_i c_i \frac{\partial T_i}{\partial t}=k_i\frac{\partial^2T_i}{\partial x^2},\quad i=1,2,3,4
```

外表面与高温环境采用对流换热边界：

```math
-k_1\frac{\partial T}{\partial x}\bigg|_{x=0}=h_{env}(T_{env}-T(0,t))
```

皮肤侧采用等效人体核心温度边界：

```math
-k_4\frac{\partial T}{\partial x}\bigg|_{x=L}=h_{skin}(T(L,t)-T_{core})
```

层间界面满足温度连续与热流连续：

```math
T_i=T_{i+1},\qquad k_i\frac{\partial T_i}{\partial x}=k_{i+1}\frac{\partial T_{i+1}}{\partial x}
```

代码使用有限体积/隐式欧拉格式离散上述方程，因而时间步长不受显式格式稳定性条件限制。

## 文件说明

- `src/solve_heat_protective_clothing.m`：主程序，计算 75°C 环境、90 分钟暴露条件下的温度场，并绘制皮肤外侧温度曲线和最终温度分布。
- `src/simulateClothingHeat1D.m`：通用一维多层导热求解函数。
- `src/scanThicknessDesign.m`：可选厚度扫描脚本，用于比较不同 II 层、IV 层厚度组合下的峰值皮肤外侧温度。

## 运行方式

在 MATLAB 中进入仓库根目录后运行：

```matlab
run('src/solve_heat_protective_clothing.m')
```

如需进行厚度扫描，运行：

```matlab
run('src/scanThicknessDesign.m')
```

> 注：题目附件中的真实材料参数与实验温度数据未包含在当前仓库中。代码内置了一组可运行的示例参数，并在脚本顶部集中定义，使用时请替换为附件 1、附件 2 的实际数据；若需参数反演，可将目标函数设为模拟皮肤温度与附件 2 测量值的最小二乘误差。
