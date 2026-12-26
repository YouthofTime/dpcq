# 斗破苍穹 Godot 4 垂直切片（v0.1）

这是一个 **Godot 4 + GDScript** 的可运行第一版垂直切片，目标优先验证：

1. **像素风格基础渲染**（整数缩放、最近邻纹理）。
2. **打斗核心闭环**（轻击→削架势→破防→处决→斗气收益）。
3. **可扩展的数据驱动骨架**（为炼药与境界系统预留结构）。

---

## 运行方式

1. 使用 Godot 4.2+ 打开仓库根目录（包含 `project.godot`）。
2. 运行主场景：`res://scenes/main/Main.tscn`（已设为默认入口）。

### 默认按键

- **移动**：方向键 / WASD（Godot 默认 `ui_*`）
- **轻击**：`J`（备用 `Z`）
- **格挡**：`K`（备用 `X`）
- **处决**：`E`（敌人破防时）

---

## 当前已实现内容

## 1) 项目基础与单例骨架

- 像素渲染设置：
  - 逻辑分辨率 `480x270`
  - `viewport` 拉伸模式
  - `integer` 整数缩放
  - 默认纹理过滤 `Nearest`
- 核心单例（Autoload）：
  - `GameEvents`：全局战斗/UI事件总线
  - `DaoQiManager`：斗气容量、收益、爆发窗口
  - `HitStop`：受击/处决顿帧
  - `CameraShake`：打击震屏

## 2) 战斗核心闭环

- 玩家状态：
  - 待机 / 移动 / 轻击 / 格挡 / 处决 / 死亡
- 1个近战敌人（`BanditEnemy`）：
  - 追击、近战攻击、受击、死亡
- 独立架势条（`PostureComponent`）：
  - 受击削减、延迟恢复、归零触发破防（失衡）
- 破防与处决：
  - 破防后出现处决提示
  - 近距离按 `E` 触发处决，获得大量斗气并触发斗气爆发增益
- 格挡与完美格挡：
  - 普通格挡减伤
  - 完美格挡窗口触发反制（削敌方架势 + 斗气奖励）
- 斗气事件：
  - 命中敌人 / 完美格挡 / 处决均触发斗气增长事件

## 3) 最小 UI

- 玩家血量条
- 玩家斗气条
- 敌方架势条
- 破防处决提示

## 4) 数据驱动骨架

Resource 结构：

- `RealmData`（境界基础属性修正）
- `EnemyData`（敌人行为与战斗参数）
- `WeaponData`（武器攻击参数）

示例资源：

- `resources/realms/fighter.tres`
- `resources/enemies/bandit.tres`
- `resources/weapons/iron_short_sword.tres`

---

## 目录结构（当前）

```text
res://
  scenes/
    main/Main.tscn
    player/Player.tscn
    enemies/BanditEnemy.tscn
    ui/HUD.tscn
  scripts/
    core/               # 单例与全局系统
    combat/             # Hitbox/Hurtbox
    components/         # Health/Posture 组件
    player/
    enemies/
    ui/
    main/
    data/               # Resource 类型定义
  resources/
    realms/
    enemies/
    weapons/
```

---

## 下一步（炼药 / 突破）

1. **炼药系统骨架（P2）**
   - 新增 `PillRecipeData / FlameData / MaterialData`
   - 接入战斗掉落材料与炼药产出
2. **境界突破流程（P2）**
   - 斗气满后触发突破节点
   - 境界推进到属性成长与技能槽位
3. **战斗手感深化（P1持续）**
   - 受击反馈动画、受击硬直、武器派生连段
   - 更精确的完美格挡窗与输入缓冲
