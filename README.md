# LinguaFrog 🐸

一个对标多邻国（Duolingo）的开源语言学习平台。用游戏化的方式，让每天学一点语言变成一件上瘾的事。

> 名字灵感：Lingua（语言）+ Frog（奶蛙）。吉祥物是一只戴红围巾的奶蛙。

## 为什么做这个

多邻国证明了游戏化对语言学习的威力：关卡路径、经验值、连续打卡、红心机制，让人每天都想回来学五分钟。但它闭源、课程不可定制、广告和付费墙越来越多。

LinguaFrog 想做的是一个开源、可自托管、课程内容社区共创的替代品——先从日语开始，框架设计成多语言通用。

## 核心玩法（对标多邻国）

- **关卡路径**：蛇形路径地图，一课一关，解锁前进
- **经验值（XP）**：答对题目得 XP，升级有成就感
- **连续打卡（Streak）**：每天学习保持火焰不断
- **红心系统**：答错扣心，心用完要等或练习恢复
- **题型**：选词翻译、听力选择、填空、配对、看图选词
- **即时反馈**：答对绿色庆祝，答错红色讲解
- **排行榜**：周榜竞争（后期）

## 技术规划

| 层 | 选型 | 理由 |
|---|---|---|
| 客户端 | Flutter（Dart） | 一套代码覆盖 Android / iOS / Web / 桌面，体验接近原生 |
| 状态管理 | Riverpod | Flutter 生态主流，适合关卡/XP 等状态 |
| 后端 | Node.js + Fastify | 轻量，部署在 Altare 免费沙盒（端口 26152） |
| 数据库 | SQLite（起步）→ PostgreSQL | 先零配置单文件，规模大了再迁 |
| 语音 | 系统 TTS（MVP）→ 预生成音频 | 先零成本跑通发音 |
| 部署 | Altare 沙盒 + 对象存储 | 后端与课程资源托管 |

## 路线图

### Phase 1：MVP（日语）
- [ ] 课程数据模型（语言 → 单元 → 关卡 → 题目）
- [ ] 日语首批课程：五十音、打招呼、数字、食物（每单元 5 关）
- [ ] 关卡路径地图 UI
- [ ] 3 种题型：选词翻译、听力选择、配对
- [ ] XP / 红心 / 连续打卡
- [ ] 本地进度保存（本地存储，无需注册）

### Phase 2：账号与同步
- [ ] 注册登录、进度云同步
- [ ] 每日目标与提醒
- [ ] 错题本与复习（间隔重复）

### Phase 3：多语言与社区
- [ ] 英语课程
- [ ] 课程编辑器，社区贡献课程包
- [ ] 排行榜与好友系统

### Phase 4：多平台发布
- [ ] Android / iOS 应用商店发布
- [ ] Web 版上线（Flutter Web）
- [ ] 桌面端（Windows / macOS / Linux）

## 课程数据格式（草案）

课程用 JSON 描述，方便社区共创：

```json
{
  "language": "ja",
  "units": [
    {
      "id": "ja-u1",
      "title": "打招呼",
      "lessons": [
        {
          "id": "ja-u1-l1",
          "title": "你好",
          "exercises": [
            {
              "type": "translate-choice",
              "prompt": "こんにちは",
              "options": ["你好", "谢谢", "再见", "早上好"],
              "answer": 0
            }
          ]
        }
      ]
    }
  ]
}
```

## 本地开发

需要先装好 [Flutter SDK](https://docs.flutter.dev/get-started/install)（3.19+）。

```bash
git clone https://github.com/wenweiqi114514wenweiqi-ux/lingua-frog.git
cd lingua-frog

# 仓库只包含 Dart 代码与课程数据，平台目录（android/ios/web 等）
# 用 flutter create 补齐（不会覆盖 lib/ 与 assets/）：
flutter create . --project-name lingua_frog --org com.linguafrog

flutter pub get
flutter run          # 接上手机/模拟器，或加 -d chrome 跑 Web 版
```

常用命令：`flutter analyze` 静态检查，`flutter test` 跑单元测试。

> 注意：`flutter create .` 生成的默认 `test/widget_test.dart` 是计数器示例，
> 与本项目无关，生成后请删除它（本项目自带 `test/course_test.dart`）。
> 听力题用系统 TTS 朗读日语，设备需有日语语音包；没有时不影响答题流程。

## 许可证

MIT

---

由 [文和希](https://github.com/wenweiqi114514wenweiqi-ux) 发起，Pax 协助开发。
