---
name: frontend-debugging
description: 系统化的CSS/前端问题诊断和修复流程，强制闭环验证
---

# Frontend Debugging Protocol

## 何时使用此Skill

**强制使用场景：**
- CSS样式不生效或被覆盖
- 响应式布局在不同分辨率下表现异常
- z-index、opacity、transform等属性失效
- 框架特定的样式冲突（WordPress/Elementor/React/Vue）
- 浏览器兼容性问题
- 任何涉及修改现有网站样式的任务

**核心原则：** 没有浏览器验证 = 没有完成任务

## 强制工作流

### 阶段1: 信息收集（Information Gathering）

在写任何代码之前，必须完成：

- [ ] **框架识别**：明确使用的框架/CMS
  ```bash
  # 检查WordPress
  curl -s URL | grep -i "wp-content\|wordpress"

  # 检查React/Vue
  curl -s URL | grep -i "react\|vue\|__next"
  ```

- [ ] **Inline Styles检测**：检查目标元素是否有内联样式
  ```javascript
  // 在浏览器console或Playwright中执行
  document.querySelector('#target').getAttribute('style')
  ```

- [ ] **Computed Styles获取**：使用browser-use或Playwright获取最终生效的样式
  ```python
  computed = page.evaluate("""
      () => {
          const el = document.querySelector('#target');
          const styles = window.getComputedStyle(el);
          return {
              'background-position': styles.backgroundPosition,
              'background-attachment': styles.backgroundAttachment,
              'z-index': styles.zIndex,
              'position': styles.position
          };
      }
  """)
  ```

- [ ] **层叠上下文探测**：检查父级元素是否创建了新的Stacking Context
  ```javascript
  // 检查可能触发层叠上下文的属性
  const parent = element.parentElement;
  const parentStyles = window.getComputedStyle(parent);
  const stackingTriggers = {
      'position': parentStyles.position !== 'static' && parentStyles.zIndex !== 'auto',
      'opacity': parseFloat(parentStyles.opacity) < 1,
      'transform': parentStyles.transform !== 'none',
      'filter': parentStyles.filter !== 'none',
      'will-change': parentStyles.willChange !== 'auto'
  };
  ```

- [ ] **CSS加载验证**：确认CSS文件是否真正加载
  ```python
  # Playwright中检查
  stylesheets = page.evaluate("() => Array.from(document.styleSheets).map(s => s.href)")
  ```

- [ ] **截图基线**：生成修改前的截图（多分辨率）
  ```python
  for width in [1920, 1440, 1280, 768]:
      page.set_viewport_size({'width': width, 'height': 1080})
      page.screenshot(path=f'before_{width}px.png')
  ```

### 阶段2: 诊断分析（Diagnosis）

- [ ] **CSS优先级计算**：使用Specificity Calculator
  ```python
  def calculate_specificity(selector):
      """
      计算CSS选择器优先级 (A, B, C)
      A: inline styles (1000)
      B: IDs (100)
      C: classes/attributes/pseudo-classes (10)
      D: elements/pseudo-elements (1)
      """
      # 示例实现
      import re
      inline = 1000 if 'style=' in selector else 0
      ids = len(re.findall(r'#[\w-]+', selector)) * 100
      classes = len(re.findall(r'\.[\w-]+|\[[\w-]+\]|:[\w-]+(?!\()', selector)) * 10
      elements = len(re.findall(r'^[\w-]+|>[\w-]+|\s[\w-]+', selector))
      return inline + ids + classes + elements
  ```

- [ ] **JavaScript动态修改检测**：检查是否有JS在运行时修改样式
  ```javascript
  // 使用MutationObserver监听
  const observer = new MutationObserver((mutations) => {
      mutations.forEach(m => {
          if (m.type === 'attributes' && m.attributeName === 'style') {
              console.log('Style changed by JS:', m.target);
          }
      });
  });
  observer.observe(element, { attributes: true });
  ```

- [ ] **框架特定陷阱识别**：
  - **WordPress/Elementor**: 检查是否有`data-settings`属性（Elementor动态样式）
  - **React**: 检查是否使用CSS-in-JS（styled-components/emotion）
  - **Vue**: 检查是否有scoped styles（`data-v-xxx`属性）

### 阶段3: 解决方案选择（Solution Selection）

按优先级顺序尝试：

#### 方案1: CSS变量 + 高优先级选择器（推荐）

**适用场景：** 需要保持CSS优雅性，同时具备JS的灵活性

```css
/* 在:root定义变量 */
:root {
    --custom-bg-position: center center;
    --custom-bg-attachment: scroll;
}

/* 使用高优先级选择器 */
body.page-id-20784 #page {
    background-position: var(--custom-bg-position) !important;
    background-attachment: var(--custom-bg-attachment) !important;
}
```

```javascript
// JavaScript中只修改变量值
document.documentElement.style.setProperty('--custom-bg-position', 'center center');
```

**优势：**
- CSS保持可读性
- JS只需修改一个变量
- 不会被插件逻辑反复重写

#### 方案2: 纯CSS（如果优先级足够）

**适用场景：** 没有inline styles冲突，且不需要动态修改

```css
/* 计算选择器优先级，确保超过现有规则 */
body.page-id-20784 #page.elementor-element {
    background-position: center center !important;
}
```

**验证：** 使用Specificity Calculator确认权重

#### 方案3: JavaScript DOM操作（最后手段）

**适用场景：** CSS完全无效，或需要对抗框架的动态修改

```javascript
// 方案3A: DOMContentLoaded时强制覆盖
document.addEventListener('DOMContentLoaded', function() {
    const element = document.querySelector('#page');
    if (element) {
        element.style.setProperty('background-position', 'center center', 'important');
        element.style.setProperty('background-attachment', 'scroll', 'important');
    }
});

// 方案3B: MutationObserver持续监听（对抗动态修改）
const targetElement = document.querySelector('#page');
const observer = new MutationObserver(() => {
    targetElement.style.setProperty('background-position', 'center center', 'important');
});
observer.observe(targetElement, {
    attributes: true,
    attributeFilter: ['style']
});
```

**警告：** 此方案性能开销较大，仅在其他方案失败时使用

### 阶段4: 验证测试（Verification - 必须完成）

**没有完成此阶段 = 任务失败**

- [ ] **异步等待逻辑**：确保在JS渲染完成后进行检测
  ```python
  # Playwright中等待特定选择器
  page.wait_for_selector('#page', state='visible')
  page.wait_for_load_state('networkidle')

  # 等待动画完成（如Lottie/Elementor动画）
  page.wait_for_timeout(2000)  # 或使用requestAnimationFrame
  page.evaluate("() => new Promise(resolve => requestAnimationFrame(resolve))")
  ```

- [ ] **Computed Styles验证**：确认样式真正生效
  ```python
  after_styles = page.evaluate("""
      () => {
          const el = document.querySelector('#page');
          const styles = window.getComputedStyle(el);
          return {
              'background-position': styles.backgroundPosition,
              'background-attachment': styles.backgroundAttachment
          };
      }
  """)

  assert after_styles['background-position'] == '50% 50%', "背景位置未生效"
  assert after_styles['background-attachment'] == 'scroll', "背景附着未生效"
  ```

- [ ] **多分辨率测试**：生成after截图并对比
  ```python
  resolutions = [
      {'width': 1920, 'height': 1080, 'name': 'desktop'},
      {'width': 1440, 'height': 900, 'name': 'laptop'},
      {'width': 1280, 'height': 800, 'name': 'small-laptop'},
      {'width': 768, 'height': 1024, 'name': 'tablet'},
      {'width': 375, 'height': 667, 'name': 'mobile'}
  ]

  for res in resolutions:
      page.set_viewport_size({'width': res['width'], 'height': res['height']})
      page.wait_for_timeout(1000)  # 等待响应式调整
      page.screenshot(path=f"after_{res['name']}_{res['width']}px.png")
  ```

- [ ] **视觉回归测试**（可选但推荐）：
  ```python
  # 使用pixelmatch或类似工具对比before/after
  from PIL import Image
  import imagehash

  before = Image.open('before_1920px.png')
  after = Image.open('after_1920px.png')

  diff = imagehash.average_hash(before) - imagehash.average_hash(after)
  print(f"图像差异度: {diff}")  # 应该有明显差异
  ```

- [ ] **生成验证报告**：
  ```markdown
  ## 验证报告

  ### 修改内容
  - 属性: background-position
  - 原值: 0px 172px
  - 新值: center center (50% 50%)

  ### Computed Styles验证
  ✅ background-position: 50% 50%
  ✅ background-attachment: scroll

  ### 多分辨率测试
  ✅ 1920px: 背景居中，右侧显示棕色
  ✅ 1440px: 背景居中，右侧显示棕色
  ✅ 1280px: 背景居中，右侧显示棕色
  ✅ 768px: 背景居中，移动端布局正常

  ### 截图对比
  - before_1920px.png vs after_1920px.png
  - before_1440px.png vs after_1440px.png
  ```

## 工具选择决策树

```
CSS问题
  │
  ├─ 是否有MCP browser-use可用？
  │   ├─ 有 → 优先使用browser-use自动化测试
  │   │       agent = Agent(task="修改并验证CSS", llm=llm)
  │   │       result = agent.run()
  │   │
  │   └─ 无 → 使用Playwright手动验证脚本
  │           from playwright.sync_api import sync_playwright
  │
  ├─ CSS !important无效？
  │   ├─ 是 → 检查inline styles
  │   │       ├─ 有inline styles → 方案1: CSS变量 + JS
  │   │       │                    或方案3: 纯JS DOM操作
  │   │       │
  │   │       └─ 无inline styles → 检查层叠上下文
  │   │                            ├─ 父元素创建了新上下文 → 调整父元素
  │   │                            └─ 无层叠问题 → 增加选择器优先级
  │   │
  │   └─ 否 → 方案2: 纯CSS解决
  │
  └─ 是否需要对抗动态修改？
      ├─ 是 → 使用MutationObserver方案
      └─ 否 → 使用DOMContentLoaded方案
```

## 框架特定处理指南

### WordPress/Elementor

**常见问题：**
1. Elementor生成inline styles，CSS `!important`可能无效
2. 动态加载的样式（通过`data-settings`属性）
3. 响应式断点由JS控制

**推荐方案：**
```javascript
// 等待Elementor完全加载
jQuery(window).on('elementor/frontend/init', function() {
    const element = document.querySelector('#page');
    element.style.setProperty('background-position', 'center center', 'important');
});
```

**WordPress兼容的实施方式：**
1. **通过functions.php添加**：
```php
function custom_css_fix() {
    ?>
    <script>
    document.addEventListener('DOMContentLoaded', function() {
        const page = document.querySelector('#page');
        if (page) {
            page.style.setProperty('background-position', 'center center', 'important');
        }
    });
    </script>
    <?php
}
add_action('wp_footer', 'custom_css_fix');
```

2. **通过Code Snippets插件**：
   - 安装Code Snippets插件
   - 创建新snippet，类型选择"JavaScript"
   - 粘贴修复代码

3. **通过Elementor Custom Code**：
   - Elementor → Custom Code → Add New
   - Location: Footer
   - 粘贴修复代码

### React (CSS-in-JS)

**常见问题：**
- styled-components/emotion生成的类名是动态的
- 样式在运行时注入

**推荐方案：**
```javascript
// 使用CSS变量配合styled-components
const StyledComponent = styled.div`
    background-position: var(--custom-bg-position, center center);
`;

// 在运行时修改
document.documentElement.style.setProperty('--custom-bg-position', 'center center');
```

### Vue (Scoped Styles)

**常见问题：**
- scoped styles生成`data-v-xxx`属性
- 外部CSS难以覆盖

**推荐方案：**
```vue
<style>
/* 使用::v-deep穿透scoped */
::v-deep .target-class {
    background-position: center center !important;
}
</style>
```

## CSS Specificity Calculator（内置工具）

```python
def calculate_specificity(selector: str) -> tuple:
    """
    计算CSS选择器优先级
    返回: (inline, ids, classes, elements)

    示例:
    calculate_specificity("body.page-id-20784 #page.elementor")
    # 返回: (0, 1, 2, 2) = 0*1000 + 1*100 + 2*10 + 2*1 = 122
    """
    import re

    # Inline styles (通过style属性)
    inline = 1000 if 'style=' in selector else 0

    # IDs
    ids = len(re.findall(r'#[\w-]+', selector)) * 100

    # Classes, attributes, pseudo-classes
    classes = len(re.findall(r'\.[\w-]+', selector)) * 10
    attributes = len(re.findall(r'\[[\w-]+.*?\]', selector)) * 10
    pseudo_classes = len(re.findall(r':(?!not|where|is)[\w-]+', selector)) * 10

    # Elements and pseudo-elements
    elements = len(re.findall(r'(?:^|[\s>+~])[\w-]+(?![\w-])', selector))
    pseudo_elements = len(re.findall(r'::[\w-]+', selector))

    total_classes = classes + attributes + pseudo_classes
    total_elements = elements + pseudo_elements

    total = inline + ids + total_classes + total_elements

    return {
        'inline': inline,
        'ids': ids,
        'classes': total_classes,
        'elements': total_elements,
        'total': total,
        'formatted': f"({inline}, {ids}, {total_classes}, {total_elements}) = {total}"
    }

# 使用示例
print(calculate_specificity("body.page-id-20784 #page"))
# 输出: (0, 1, 1, 2) = 112

print(calculate_specificity("style='background: red'"))
# 输出: (1000, 0, 0, 0) = 1000
```

## 反模式警告（Anti-Patterns）

### ❌ 禁止行为

1. **不验证就声称"已修复"**
   ```
   错误: "我已经添加了CSS，应该可以了"
   正确: "我已添加CSS，现在运行验证脚本确认..."
   ```

2. **只看源码CSS，不检查computed styles**
   ```
   错误: 只读取.css文件内容
   正确: 使用getComputedStyle()检查浏览器实际应用的样式
   ```

3. **假设!important一定有效**
   ```
   错误: "加了!important就一定能覆盖"
   正确: "检查是否有inline styles或更高优先级的规则"
   ```

4. **不考虑框架特性**
   ```
   错误: 对WordPress网站使用通用CSS方案
   正确: 检查Elementor的data-settings和动态样式
   ```

5. **不提供多分辨率测试**
   ```
   错误: 只在1920px测试
   正确: 测试1920/1440/1280/768/375px
   ```

6. **忽略异步加载**
   ```
   错误: page.goto(url); page.screenshot()
   正确: page.goto(url); page.wait_for_load_state('networkidle'); page.screenshot()
   ```

### ✅ 最佳实践

1. **始终使用验证脚本**
2. **生成before/after截图对比**
3. **记录computed styles的变化**
4. **提供框架兼容的实施方案**
5. **使用CSS变量保持优雅性**
6. **计算选择器优先级避免猜测**

## 成功标准检查清单

任务完成前必须满足：

- [ ] 提供可执行的Playwright验证脚本
- [ ] 生成至少3个分辨率的before/after截图
- [ ] 确认computed styles符合预期（有assert语句）
- [ ] 多分辨率测试全部通过
- [ ] 提供框架兼容的实施方案（WordPress/React/Vue）
- [ ] 生成验证报告（markdown格式）
- [ ] 如果使用JavaScript方案，说明为什么CSS方案失败

## 验证脚本模板

```python
#!/usr/bin/env python3
"""
CSS修复验证脚本
用途: 验证CSS修改在真实浏览器中的效果
"""

from playwright.sync_api import sync_playwright
import time
import json

def verify_css_fix():
    with sync_playwright() as p:
        # 启动浏览器（根据需要配置代理）
        browser = p.chromium.launch(
            headless=False,
            proxy={'server': 'http://127.0.0.1:7897'} if NEEDS_PROXY else None
        )

        page = browser.new_page(viewport={'width': 1920, 'height': 1080})

        print('🌐 访问网站...')
        page.goto('TARGET_URL', wait_until='domcontentloaded', timeout=60000)

        # 等待异步内容加载
        page.wait_for_load_state('networkidle')
        page.wait_for_selector('#target-element', state='visible')
        time.sleep(2)  # 额外等待动画

        print('\n📊 修改前 - Computed Styles:')
        before_styles = page.evaluate("""
            () => {
                const el = document.querySelector('#target-element');
                const styles = window.getComputedStyle(el);
                return {
                    'property1': styles.property1,
                    'property2': styles.property2
                };
            }
        """)
        print(json.dumps(before_styles, indent=2))

        # 多分辨率截图 - Before
        resolutions = [1920, 1440, 1280, 768]
        for width in resolutions:
            page.set_viewport_size({'width': width, 'height': 1080})
            time.sleep(1)
            page.screenshot(path=f'before_{width}px.png')
            print(f'📸 Before - {width}px')

        # 回到1920px应用修复
        page.set_viewport_size({'width': 1920, 'height': 1080})
        time.sleep(1)

        print('\n🔧 应用CSS修复...')

        # 方案1: CSS变量 + JS
        page.evaluate("""
            () => {
                document.documentElement.style.setProperty('--custom-property', 'value');
            }
        """)

        # 或方案3: 纯JS
        page.evaluate("""
            () => {
                const el = document.querySelector('#target-element');
                el.style.setProperty('property1', 'value1', 'important');
                el.style.setProperty('property2', 'value2', 'important');
            }
        """)

        time.sleep(2)

        print('\n📊 修改后 - Computed Styles:')
        after_styles = page.evaluate("""
            () => {
                const el = document.querySelector('#target-element');
                const styles = window.getComputedStyle(el);
                return {
                    'property1': styles.property1,
                    'property2': styles.property2
                };
            }
        """)
        print(json.dumps(after_styles, indent=2))

        # 验证
        assert after_styles['property1'] == 'expected_value1', \
            f"property1验证失败: {after_styles['property1']}"
        assert after_styles['property2'] == 'expected_value2', \
            f"property2验证失败: {after_styles['property2']}"

        print('✅ Computed Styles验证通过')

        # 多分辨率截图 - After
        for width in resolutions:
            page.set_viewport_size({'width': width, 'height': 1080})
            time.sleep(1)
            page.screenshot(path=f'after_{width}px.png')
            print(f'📸 After - {width}px')

        print('\n' + '='*70)
        print('✅ 验证完成！')
        print('='*70)
        print('\n生成的截图:')
        for width in resolutions:
            print(f'  before_{width}px.png → after_{width}px.png')
        print('='*70)

        time.sleep(5)
        browser.close()

if __name__ == '__main__':
    verify_css_fix()
```

## 总结

这个Skill的核心理念：

1. **强制验证** - 没有浏览器测试 = 没有完成
2. **系统诊断** - 不猜测，用工具确认
3. **框架意识** - WordPress/React/Vue有不同的陷阱
4. **优雅降级** - 优先CSS变量，最后才用纯JS
5. **完整文档** - 提供截图、报告、实施方案

**记住：AI最大的弱点是缺少真实环境的反馈循环。这个Skill就是为了建立这个循环。**
