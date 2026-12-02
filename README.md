# VRM 人物系统

将本仓放在 Godot 工程的 `games/assets/TGP_vrm_character_system/`。在工程根目录安装 [V-Sekai/godot-vrm](https://github.com/V-Sekai/godot-vrm/tree/e15199f980064028bfa4fbee5e70dddb82dd55c3) 的 `addons/vrm` 与 `addons/Godot-MToon-Shader`，在工程根目录执行下列命令应用本包的两处插件文件修正，再启用两项编辑器插件并导入模型。TouhouGensokyoParty 主仓已经包含这些修正。

```sh
git apply games/assets/TGP_vrm_character_system/authoring/godot_vrm.patch
```

补丁保留含逗号的作者名，修正重定向后的瞄准约束，并将约束的运行时节点引用限定在各角色实例内。

在 Godot 中打开 `authoring/preview.tscn` 并按 F6，可观看 pixiv Inc. 的 Twist Sample 和 VirtualCast, Inc. 的 Seed-san 交替待机、转身。两者共用同一份身体动作库。

将 `vrm_character.tscn` 实例化到自己的 3D 场景即可显示默认模型。要使用其他 VRM 1.0 人物，将其拖入工程，导入后在角色实例的 `avatar_scene` 指定该资源。编辑器导入负责解析人形骨架、表情、材质、弹簧链和模型碰撞体。模型作者决定可用的表情和物理链。

角色就绪后可读取 `metadata.title`、`metadata.authors`、`metadata.humanoid_bone_mapping`、`skeleton` 以及 `expressions.get_animation_list()`。调用 `play_motion(&"turn")` 或 `play_motion(&"idle")` 切换身体动作。`motions` 可换成自己的 AnimationLibrary，轨道相对于标准人形骨架，例如 `.:Hips`。表情沿用导入模型的 AnimationPlayer。示例模型授权见 [ASSET_LICENSES.md](ASSET_LICENSES.md)。

## 玩家与第三人称相机

实例化 `vrm_player.tscn`，通过 `set_motion_input(world_direction, sprint, jump_pressed)` 提交世界 X/Z 平面方向、冲刺保持和跳跃按下沿。角色使用胶囊碰撞、地面加减速、空中转向和短暂的跳跃缓冲。

本地相机实例使用 `orbit_camera.tscn`，入树前将 `target` 指向玩家，输入端可调用 `orbit` 和 `zoom`。联网时房主模拟碰撞，远端关闭玩家物理处理，通过 `apply_replica_pose(position, heading, speed, grounded, delta)` 插值并选择本地动作。正式接入见小游戏 TGP_vrm_glass_bridge。
