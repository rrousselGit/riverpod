# Riverpod 中文术语对照与译名说明

本文档说明 [Riverpod 中文文档](https://riverpod.dev/zh-Hans/) 里核心术语的译法和理由，方便读者对照英文 API 文档和社区讨论。
中文文档中，这些术语在每页第一次出现时带有上标“注”，点击即可跳转到这里对应的小节。

Riverpod 的很多设计来自函数式编程（FP）：派生状态是纯函数，缓存是记忆化，依赖是一张有向无环图，副作用被单独隔离。
所以选译名时，我们尽量让中文读者能把它和已经熟悉的 FP / 响应式编程概念对上号，而不是只做字面翻译。

## 总原则

1. **API 名不译**：`Ref`、`Notifier`、`AsyncValue`、`Mutation` 等类名、方法名一律保留英文并加反引号。翻译的只是正文里的“概念”。
2. **优先使用计算机领域已有的通用译名**（如“副作用”“缓存”“释放资源”），不自造新词。
3. **一个英文概念只对应一个中文词，一个中文词也只对应一个英文概念**，避免同一个中文词在不同页面指不同的东西
   （“变更”改成“突变”就是这个原因，见下文）。
4. 首次出现时用“中文（English）”括注，方便读者对照英文 API 文档和社区讨论。

## 核心概念

### provider → 提供者程序

**FP 视角**：provider 本质上是一个**带记忆化（memoization）的函数**，它的“参数”是它 `watch` 的其他 provider。
第一次被读取时才求值（惰性求值，lazy evaluation），结果被缓存，依赖不变就直接复用。
只从其他 provider 派生值的 provider 就是一个纯函数；但 provider 也可以有副作用，例如英文指南里通过 HTTP 请求获取数据的 `FutureProvider`。
它不是纯函数，却同样会被缓存、参与依赖图。所以这里的类比只取“记忆化 + 依赖图”这部分，并不是说所有 provider 都必须是纯函数。
从这个角度看，整个应用的状态就是一张由 provider 组成的**依赖图**，每个节点的值都由上游节点派生（derived state），
和电子表格的单元格公式、或 FRP（函数式响应式编程）里的 *behavior / signal* 是一回事。

**为什么不译成“提供者”**：“提供者 / 提供程序”在依赖注入（DI）语境里通常指“把一个现成对象交给你”的东西，是静态的。
Riverpod 的 provider 是一段会运行、会重算、有生命周期的**计算**，加上“程序”二字是为了强调它是可执行的逻辑，而不只是一个值的容器。
这也是现有中文译文一直在用的译法，沿用可以保持一致。

### notifier → 通知者程序

**FP 视角**：如果说只做派生的 provider 像纯函数，notifier 就是**带状态的那部分**：它持有当前状态，并暴露修改状态的方法。
可以类比 Elm 架构 / Redux 里的 `update` / reducer：外部发出“意图”，notifier 计算出**新的不可变状态**替换旧状态，然后通知依赖它的节点重算。

**译名**：沿用观察者模式中 notifier 的角色“通知者”，加“程序”与“提供者程序”保持对称。

### ref → ref / `Ref`

**FP 视角**：`ref` 很像 *Reader monad* 里的“环境”：provider 通过它读取其他 provider（读取环境），
也通过它注册生命周期回调。它不是一个“引用”变量，所以**不翻译成“引用”**，避免和 Dart 的对象引用混淆。

### watch / read / listen → 观察 / 读取 / 监听

这三个词的区别是 Riverpod 的核心，必须严格区分：

| 英文 | 中文 | FP / 响应式语义 |
| --- | --- | --- |
| `ref.watch` | 观察 | 建立**依赖边**：上游变了，当前节点会重新求值。相当于在依赖图里声明“我是你的函数”。 |
| `ref.read` | 读取 | **一次性取样**当前值，不建立依赖。相当于在命令式代码里读一下快照。 |
| `ref.listen` | 监听 | 上游变化时执行**回调**（通常是副作用），但当前节点自身不重算。相当于 FRP 里订阅 *event stream*。 |

“观察”用于 watch，是因为它和“观察者模式”“可观察对象（Observable）”的译法一致，强调的是持续跟踪；
“监听”用于 listen，和 Dart / Flutter 社区对 `addListener`、`StreamSubscription` 的常用译法一致。

### dispose → 释放

**FP 视角**：provider 的生命周期就是函数式编程里经典的 **获取—释放（acquire / release）** 模式，
对应 Haskell 的 `bracket`、Cats Effect / ZIO 的 `Resource`、Rust 的 RAII：创建时获取资源（订阅、连接、计时器），
不再需要时**释放**它。`autoDispose` 则更接近**引用计数**：没有任何监听者时，状态和资源被自动回收。

**为什么从“处置”改成“释放”**：
- “释放”是中文计算机文献里的通用说法：释放内存、释放资源、释放锁。读者一看就知道是“生命周期结束、回收资源”。
- “处置”是 dispose 的字面翻译，在中文技术语境里很少用，读起来像“处理掉、惩处”，含义模糊。
- .NET 的 `IDisposable` 中文文档也常写作“释放非托管资源”，有先例。

相关译法：autoDispose → 自动释放；`ref.onDispose` → 保留 API 名，正文写“在释放时调用”；disposed → 已释放。

### mutation → 突变

**FP 视角**：FP 的核心约束是**不可变（immutability）**：状态不被原地修改，而是由纯函数派生新值。
**mutation** 正是这条约束的反面：一次对外部世界产生影响的写操作，例如提交表单、调用 POST 接口。
Riverpod 3.0 的 `Mutation` 把这种“写”从“读”（provider）里单独拎出来，给它加上 idle / pending / success / error 状态，
让 UI 能对副作用做出响应。这和 GraphQL 把操作分成 *query*（读）和 *mutation*（写），
以及 TanStack Query 的 `useQuery` / `useMutation` 是同一种划分。

**为什么从“变更”改成“突变”**：
- “变更”在译文里已经大量用于 *change*（“破坏性变更”“变更内容”“完整的变更列表”），
  再拿它翻 mutation，同一页上会出现两个意思完全不同的“变更”，违反“一词一义”原则。
- “突变”强调这是一次**不连续的、打破纯派生关系**的状态改变，正好对应 FP 里 mutation 与 immutability 的对立：
  provider 图里的值都是“推导”出来的，只有 mutation 是从外部“突然”改变世界的。
- 代价：GraphQL 中文社区多用“变更”翻 mutation，生物学里“突变”另有含义。所以首次出现时一律写“突变（mutation）”，方便读者对照。

**一般意义上的 mutate 也译“突变”**，不按上下文换成“修改”“改变”。例如：
- “返回一个 `List` 然后突变这个列表，并不会触发重建”（`how_to/select`）；
- “需要在突变对象之前先复制一份”（`concepts2/observers`）；
- “通过直接给 `state` 重新赋值来应用突变”（`migration/from_change_notifier`）。

理由是：在 FP 语境里，这两种用法本来就是同一个概念，都是“对状态做了一次不是由纯函数派生出来的改变”。
`Mutation` 功能只是把这个概念做成了一个可以被观察的对象。如果一般用法译“修改”、功能名译“突变”，
读者就看不出 `Mutation` 名字的来由，也看不出“原地突变 List 不会触发重建”和“不可变性”之间的关系。
所以英文是 mutate / mutation 时，正文统一用“突变”；要区分时，指功能本身就写 `Mutation` 或“突变（实验性）”。

**例外：mutable / immutable 译“可变 / 不可变”**，不译“可突变 / 不可突变”。
mutation 指的是一次具体的“写”，是一个动作；mutable / immutable 说的是数据类型本身允不允许原地修改，是一种性质，
在 Dart、Flutter 以及整个 FP 中文资料里，“可变 / 不可变（性）”已经是固定说法。
硬套成“不可突变”，并不会让读者多理解一点，反而读着别扭，也会和“突变（实验性）”这个功能名混在一起。
所以“突变”只用于动作（mutate、mutation），描述性质时用“可变 / 不可变”。

和“突变”区分开的词：
- change → 变更（“破坏性变更”）或 改变；
- update → 更新；
- modify / edit → 修改。

这样读者看到“突变”，就知道原文一定是 mutate / mutation。

### side effect → 副作用

FP 的标准术语，指函数在返回值之外对外部世界产生的影响（网络请求、写数据库、弹出提示）。
provider 的初始化可以包含读取型的副作用，例如发起 GET 请求获取数据；
而修改外部世界的写操作（提交表单、POST 请求）通常放在 notifier 的方法或 mutation 里。

### family → family（不译）

**FP 视角**：family 就是**按参数索引的函数族**：`userProvider(id)` 对每个不同的 `id` 都是图中一个独立的节点，各自缓存。
数学上可以叫“函数族”，但它在 Riverpod 里是一个具体的 API 修饰符（`.family`），翻译反而会让读者找不到对应的 API，所以保留英文，
写作“family 提供者程序”。

### override → 覆盖；scope → 作用域

**FP 视角**：override 相当于**替换环境**：在某个 `ProviderScope` / `ProviderContainer` 范围内，把某个 provider 换成另一个实现，
测试时注入假数据就是这样做的。scope 的语义和编程语言里的**词法作用域**一样：内层可以遮蔽（shadow）外层的同名绑定。
所以分别沿用“覆盖”“作用域”这两个通用译名。

### invalidate / refresh / rebuild → 使失效 / 刷新 / 重建

- invalidate：标记缓存失效，不会立即重新求值。如果 provider 正在被监听，通常会在下一帧开始时重新求值；
  如果当前没有被监听，要等到下一次被读取（例如 `ref.read`）或再次被监听时才会重新求值（见常见问题）。译“使失效”，与“缓存失效（cache invalidation）”一致。
- refresh：立即失效并重新求值（急切）。译“刷新”。
- rebuild：widget 或 provider 重新执行 build。译“重建”，与 Flutter 中文社区一致。

### AsyncValue（不译）

**FP 视角**：`AsyncValue` 是一个**代数数据类型（和类型，sum type）**：`AsyncData | AsyncLoading | AsyncError`，
可以看作 `Either` / `Result` 再加一个“加载中”分支。Dart 3 的 `switch` 模式匹配正是对这个和类型做穷尽匹配。
类名不译，正文可以写“异步值”。

## 其他术语

| 英文 | 中文 | 说明 |
| --- | --- | --- |
| consumer | 消费者 | 生产者—消费者模式的通用译法；`Consumer`、`ConsumerWidget` 保留原名 |
| container / `ProviderContainer` | 容器 | 依赖图和全部状态的宿主 |
| observer / `ProviderObserver` | 观察者 | 观察者模式；类名不译 |
| cache / memoization | 缓存 / 记忆化 | memoization 是 FP 术语，指按参数缓存纯函数的结果 |
| mutable / immutable / immutability | 可变 / 不可变 / 不可变性 | 描述性质，不译“突变”，见上文“mutation → 突变”的例外 |
| derived state | 派生状态 | |
| state | 状态 | |
| offline persistence | 离线持久化 | |
| retry | 重试 | |
| code generation / codegen | 代码生成 | |
| hooks | hooks（不译） | 指 `flutter_hooks`，社区普遍不译 |
| widget | widget（不译） | 新译文统一用 widget，旧译文里的“小部件”逐步替换 |
| lint | lint（不译） | |
| breaking change | 破坏性变更 | “变更”只用于 change |
