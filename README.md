# EJSS 简体中文补丁

适用于 **Windows 上的 JavaScript EJS 6.1 Beta（build 201115）**。补丁把界面汉化和中文「弹簧振子」示例合并到一次安装中。安装后可分别启动中文版和英文版。

## 1. 下载原版 EJSS 和补丁

1. 下载 [官方 JavaScript EJS 6.1 Beta（201115）ZIP](https://gitlab.com/ejsS/JavaScriptEditor/release/-/raw/master/JavaScript_EJS_6.1%20BETA_201115.zip)。也可从 [EJSS 项目发布仓库](https://gitlab.com/ejsS/JavaScriptEditor/release) 查找同名文件。
2. 把官方 ZIP 解压到你有写入权限的文件夹，例如 `D:\EJSS 6.1\EJSS`。解压完成后，在这个文件夹里应当能直接看到 `EjsConsole.jar`、`bin`、`lib` 和 `workspace`。如果压缩工具自动多套了一层目录，安装时选择最内层包含这些文件的目录。
3. 下载 [本仓库补丁 ZIP](https://github.com/zhchhe/ejss-zh-cn/archive/refs/heads/main.zip)，或在仓库主页选择 **Code → Download ZIP**。将补丁解压到另一个目录，例如 `D:\EJSS 6.1\ejss-zh-cn-main`。

官方 ZIP 的 SHA-256 校验值为：

~~~
2D66E6279EBE76A31D5C6A4694FAA4FC36DE6DBBC3F01C85AD7DE93E5909C3DF
~~~

如需核对，在下载目录打开 PowerShell 并运行：

~~~powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '.\JavaScript_EJS_6.1 BETA_201115.zip'
~~~

[ComPADRE 的 EJS 5.3 条目](https://www.compadre.org/osp/items/detail.cfm?ID=7305)和[在线 Web EJS](https://www.um.es/fem/wikis/runwebejs/)是不同版本。此补丁适用于上面的桌面版构建。

## 2. 检查 Java

在 PowerShell 中运行：

~~~powershell
java -version
where.exe javaw
~~~

补丁的显示层使用 Java 17 字节码。Windows 10 x64 上已使用 Java 17 和 Java 22 验证，建议使用 64 位 Java 17 或更新版本。电脑还没有合适的 Java 时，可下载 [Eclipse Temurin 17（Windows x64）](https://adoptium.net/temurin/releases/?arch=x64&os=windows&package=jdk&version=17)。可以安装后配置 `PATH`，也可以使用 ZIP 便携版，将 `JAVA_HOME` 指到解压后的 JDK 根目录。启动入口会优先尝试 `JAVA_HOME\bin\javaw.exe`，然后再查找 `PATH` 中的 Java。

## 3. 应用补丁

1. 如果 EJSS 已打开，请先保存工作。
2. 在资源管理器打开解压后的 **补丁目录**。点击地址栏，输入 `powershell`，按回车。
3. 将下面命令的路径替换为 **EJSS 原版目录**，然后执行：

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-Patch.ps1 -EJSSPath 'D:\EJSS 6.1\EJSS'
~~~

若 PowerShell 因下载来源标记拦截脚本，先核对仓库来源和脚本内容。确认后可对这一个脚本运行 `Unblock-File -LiteralPath .\Install-Patch.ps1`，再执行安装命令。命令里的执行策略只适用于新开的 PowerShell 进程。

安装完成后，打开 **EJSS 原版目录**：

- 双击 **Start EJSS zh-CN.cmd**，打开简体中文界面和中文版弹簧振子。
- 双击 **Start EJSS en-US.cmd**，打开英文界面和英文原件。
- 在中文版里使用「文件 → 打开」可以打开自己的 `.ejss` 模型。修改内置示例时，可用「另存为」保存自己的副本。

脚本校验两个原版 JAR 和英文示例的 SHA-256。生成文件均在选定的目录，已有不同内容的同名文件会保留。安装可重复执行。已用旧版汉化补丁的用户也可把新版装入原版程序目录，两个新版启动入口独立于旧入口。

## 4. 验证和导出

打开中文版弹簧振子后，可按以下顺序核对：

1. 在「说明」中切换「简介」和「活动」，检查标题与正文。
2. 在「HTML 视图」展开组件树，双击「绘图面板」检查中文属性。将鼠标悬停在节点或属性上可查到原标识符。
3. 打开右侧的「EJSS 选项」，检查运行、导出、外观、数字资源库和作者页面。
4. 使用右侧运行按钮预览。点击打包按钮生成网页 ZIP，输出在 `workspace\export`。将 ZIP 完整解压，用 Edge 或 Chrome 打开后缀为 `_Simulation.xhtml` 的网页，并保留旁边的资源目录。
5. 点击仿真里的播放／暂停按钮，检查振子和图表是否更新。

中文示例来自原版模型的本地副本，介绍、活动、模型备注、图表标签和按钮提示已本地化。代码、公式、原始标识符和示意图沿用原版。自己的模型正文和变量仍由模型文件决定。在线帮助和少量第三方或硬编码提示可能仍显示英文。

## 5. 故障排查和恢复

| 现象 | 处理方法 |
| --- | --- |
| 提示原版版本不匹配 | 核对下载的是 6.1 Beta（201115），并检查所选目录是否直接含有 `lib`。 |
| 提示英文示例不匹配 | 原示例可能编辑过。保留当前文件，使用一份全新解压的原版安装补丁。 |
| 双击打不开 | 检查 Java 版本、`JAVA_HOME` 与 `PATH`。如安装了多个版本，确认启动器选到 Java 17 或更新版本。 |
| 打开了汉化界面，但加载的是旧英文示例 | 请用新版的 `Start EJSS zh-CN.cmd`，或手动打开 `workspace\source\JavascriptExamples\MassAndSpring_zh_CN.ejss`。 |
| 网页仿真无法加载图表或图片 | 把整个导出包解压到同一个文件夹，保留 `_ejs_library` 及示例图片目录。 |

要回到英文版，直接使用 `Start EJSS en-US.cmd` 或原版启动方式。补丁添加的文件为两个启动入口、`ejss-zh-cn-addon` 文件夹和 `workspace\source\JavascriptExamples\MassAndSpring_zh_CN.ejss`。如需清理补丁，可在关闭 EJSS 后移走这几项。如果已经编辑过中文示例，请先另存自己的版本。

## 项目结构和构建

- [安装脚本](Install-Patch.ps1)在本机把翻译叠加到官方语言资源，并生成中文示例。
- [界面翻译](translations/ui)和[示例差异](translations/example/MassAndSpring.json)可直接检查和编辑。
- [显示层 Java 源码](src/ChineseEditor.java)负责组件树、属性窗口及固定界面标签。安装包已附编译好的 `runtime/display-layer.jar`。

维护者可从仓库目录使用 Java 17 或更新的 JDK 重建显示层：

~~~powershell
$ejss = 'D:\EJSS 6.1\EJSS'
javac --release 17 -encoding UTF-8 -cp "$ejss\lib\*" -d .\build .\src\ChineseEditor.java
jar --create --file .\runtime\display-layer.jar -C .\build .
~~~

## 来源、署名和许可

- EJSS 由 Francisco Esquembre 等开发。原版程序分别从[上游源码项目](https://gitlab.com/ejsS/tool)及[发行仓库](https://gitlab.com/ejsS/JavaScriptEditor/release)获取。[ComPADRE 的桌面版项目页](https://www.compadre.org/osp/items/detail.cfm?ID=7305)标示 GNU GPL v3。
- 汉化显示层与安装脚本使用 [GPL-3.0](LICENSE)。[Ekit 富文本编辑器](https://www.hexidec.com/ekit.php)的补充翻译沿用其 [LGPL-2.1](LICENSES/LGPL-2.1.txt) 条款。
- 「Mass and Spring」示例作者为 **Wolfgang Christian、Francisco Esquembre**。示例变更仅以差异形式提供，由安装脚本从用户手中的官方示例生成中文副本。原示例导出页标示 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)。
- 部分界面文案使用 [Argos Translate](https://github.com/argosopentech/argos-translate/) 离线辅助翻译。安装与使用补丁无需翻译模型或联网。