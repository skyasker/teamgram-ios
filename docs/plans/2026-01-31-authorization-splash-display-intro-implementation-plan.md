# Authorization Splash Display Intro Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace RMIntro with a Display-based splash intro inside `AuthorizationSequenceSplashController` and `AuthorizationSequenceSplashControllerNode`, preserving the 6-page tour, animations, dots, Start button, and suggested language flow.

**Architecture:** Keep `AuthorizationSequenceSplashController` as coordinator for localization and navigation, while `AuthorizationSequenceSplashControllerNode` owns all UI (paging, animation, text, dots, buttons). Node exposes closures for actions and provides snapshot helpers for transition.

**Tech Stack:** Swift, Display/AsyncDisplayKit, AnimatedStickerNode, SwiftSignalKit, Markdown.

> Note: User requested **no commits** during implementation. Commit steps are included for completeness per workflow but should be skipped when executing.

## Task 1: Add localized string lookup + markdown rendering helpers

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift`

**Step 1: Write the failing test**
No existing AuthorizationUI test harness. Add a temporary debug-only self-check function to validate that `Tour.Title1` lookup falls back to key when missing.

```swift
#if DEBUG
private func _debugAssertTourTitleLookup(strings: PresentationStrings) {
    let value = localizedString(for: "Tour.Title1", strings: strings, fallback: "Tour.Title1")
    assert(!value.isEmpty)
}
#endif
```

**Step 2: Run test to verify it fails**
Manual: call `_debugAssertTourTitleLookup` in `init` before helper exists; expect compiler error (missing symbol).

**Step 3: Write minimal implementation**
Add a localized string helper and markdown parser for page descriptions.

```swift
private func localizedString(for key: String, strings: PresentationStrings, fallback: String) -> String {
    if let value = strings.primaryComponent.dict[key] {
        return value
    }
    if let value = strings.secondaryComponent?.dict[key] {
        return value
    }
    return fallback
}

private func introAttributedText(_ text: String, font: UIFont, boldFont: UIFont, color: UIColor) -> NSAttributedString {
    let body = MarkdownAttributeSet(font: font, textColor: color)
    let bold = MarkdownAttributeSet(font: boldFont, textColor: color)
    return parseMarkdownIntoAttributedString(text, attributes: MarkdownAttributes(body: body, bold: bold, link: body, linkAttribute: { _ in nil }), textAlignment: .center)
}
```

**Step 4: Run test to verify it passes**
Manual: ensure `_debugAssertTourTitleLookup` compiles and app launches in Debug.

**Step 5: Commit**
Skip (user request).

## Task 2: Build Display-based intro pages and paging container

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift`

**Step 1: Write the failing test**
Manual: create a temporary stub `IntroPageNode` that doesn’t render; run and verify blank UI (expected failure).

**Step 2: Run test to verify it fails**
Manual: Launch splash screen, confirm intro pages are empty.

**Step 3: Write minimal implementation**
Implement `IntroPageNode`, paging scroll node, dots, and layout.

```swift
private final class IntroPageNode: ASDisplayNode {
    let animationNode: AnimatedStickerNode
    let titleNode: ASTextNode
    let textNode: ASTextNode

    init(animationName: String, title: NSAttributedString, text: NSAttributedString) {
        self.animationNode = DefaultAnimatedStickerNodeImpl()
        self.titleNode = ASTextNode()
        self.textNode = ASTextNode()
        super.init()

        self.animationNode.setup(source: AnimatedStickerNodeLocalFileSource(name: animationName), width: 320, height: 320, playbackMode: .loop, mode: .direct(cachePathPrefix: nil))
        self.animationNode.visibility = false

        self.titleNode.attributedText = title
        self.titleNode.displaysAsynchronously = false
        self.titleNode.maximumNumberOfLines = 2
        self.titleNode.truncationMode = .byWordWrapping

        self.textNode.attributedText = text
        self.textNode.displaysAsynchronously = false
        self.textNode.maximumNumberOfLines = 0

        self.addSubnode(self.animationNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
    }

    func updateLayout(_ size: CGSize, animationSize: CGSize, titleSize: CGSize, textSize: CGSize, transition: ContainedViewLayoutTransition) {
        let animationFrame = CGRect(origin: CGPoint(x: floor((size.width - animationSize.width) / 2.0), y: 0.0), size: animationSize)
        transition.updateFrame(node: self.animationNode, frame: animationFrame)

        let titleFrame = CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) / 2.0), y: animationFrame.maxY + 16.0), size: titleSize)
        transition.updateFrame(node: self.titleNode, frame: titleFrame)

        let textFrame = CGRect(origin: CGPoint(x: floor((size.width - textSize.width) / 2.0), y: titleFrame.maxY + 12.0), size: textSize)
        transition.updateFrame(node: self.textNode, frame: textFrame)
    }
}
```

Add to `AuthorizationSequenceSplashControllerNode`:

```swift
private let scrollNode: ASScrollNode
private let pageControlNode: PageControlNode
private let startButton: SolidRoundedButtonNode
private let alternativeLanguageButton: HighlightTrackingButtonNode
private var pageNodes: [IntroPageNode] = []
private var currentPage: Int = 0

var startPressed: (() -> Void)?
var alternativeLanguagePressed: ((String) -> Void)?

override init() {
    self.scrollNode = ASScrollNode()
    self.scrollNode.view.isPagingEnabled = true
    self.scrollNode.view.showsHorizontalScrollIndicator = false
    self.pageControlNode = PageControlNode(dotColor: .white, inactiveDotColor: .lightGray)
    self.startButton = SolidRoundedButtonNode(title: "", theme: SolidRoundedButtonTheme(theme: PresentationTheme.defaultTheme), height: 50.0, cornerRadius: 13.0, gloss: true)
    self.alternativeLanguageButton = HighlightTrackingButtonNode()
    super.init()

    self.addSubnode(self.scrollNode)
    self.addSubnode(self.pageControlNode)
    self.addSubnode(self.startButton)
    self.addSubnode(self.alternativeLanguageButton)

    self.scrollNode.view.delegate = self
    self.startButton.pressed = { [weak self] in self?.startPressed?() }
    self.alternativeLanguageButton.addTarget(self, action: #selector(self.alternativeLanguageTapped), forControlEvents: .touchUpInside)
}
```

**Step 4: Run test to verify it passes**
Manual: pages render with animation + text; dots appear; Start button visible.

**Step 5: Commit**
Skip (user request).

## Task 3: Populate content, map animations, and wire strings

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift`

**Step 1: Write the failing test**
Manual: set titles to empty; expect visible placeholder. (Should fail once real strings added.)

**Step 2: Run test to verify it fails**
Manual: verify placeholder shows.

**Step 3: Write minimal implementation**
Create `IntroPageContent` array and instantiate pages in order 1,2,6,3,4,5.

```swift
private struct IntroPageContent {
    let titleKey: String
    let textKey: String
    let animationName: String
}

private let pageOrder: [IntroPageContent] = [
    .init(titleKey: "Tour.Title1", textKey: "Tour.Text1", animationName: "IntroMessage"),
    .init(titleKey: "Tour.Title2", textKey: "Tour.Text2", animationName: "IntroPhone"),
    .init(titleKey: "Tour.Title6", textKey: "Tour.Text6", animationName: "IntroFragment"),
    .init(titleKey: "Tour.Title3", textKey: "Tour.Text3", animationName: "IntroPassword"),
    .init(titleKey: "Tour.Title4", textKey: "Tour.Text4", animationName: "IntroMail"),
    .init(titleKey: "Tour.Title5", textKey: "Tour.Text5", animationName: "IntroLetter")
]
```

Build attributed strings with `introAttributedText` and update `pageControlNode.pagesCount = pageNodes.count`.

**Step 4: Run test to verify it passes**
Manual: titles/texts are localized and bolded where `**` appears.

**Step 5: Commit**
Skip (user request).

## Task 4: Layout, paging behavior, and animation visibility

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashControllerNode.swift`

**Step 1: Write the failing test**
Manual: disable paging update; dots don’t update. (Expected failure.)

**Step 2: Run test to verify it fails**
Manual: swipe pages and confirm dots don’t update.

**Step 3: Write minimal implementation**
Implement `scrollViewDidScroll`, `updateCurrentPage`, layout logic, and animation visibility.

```swift
func scrollViewDidScroll(_ scrollView: UIScrollView) {
    let page = Int(round(scrollView.contentOffset.x / max(scrollView.bounds.width, 1.0)))
    if page != self.currentPage {
        self.currentPage = page
        self.pageControlNode.setPage(CGFloat(page))
        for (index, node) in self.pageNodes.enumerated() {
            node.animationNode.visibility = index == page
        }
    }
}
```

In `containerLayoutUpdated`, compute sizes and frames for scroll view, pages, dots, and buttons.

**Step 4: Run test to verify it passes**
Manual: dots update with swipes; only current animation plays.

**Step 5: Commit**
Skip (user request).

## Task 5: Controller wiring and removing RMIntro

**Files:**
- Modify: `submodules/AuthorizationUI/Sources/AuthorizationSequenceSplashController.swift`

**Step 1: Write the failing test**
Manual: remove `RMIntroViewController` but keep old references; compile should fail.

**Step 2: Run test to verify it fails**
Manual: build/compile to confirm missing symbols.

**Step 3: Write minimal implementation**
Remove `RMIntro` import and all `RMIntroViewController` usage. Use Node APIs instead.

Key changes:
```swift
// remove: import RMIntro
// remove: private let controller: RMIntroViewController
// remove: startButton property and addControllerIfNeeded lifecycle forwarding

public override func loadDisplayNode() {
    let node = AuthorizationSequenceSplashControllerNode(theme: self.theme)
    node.startPressed = { [weak self] in self?.activateLocalization("en") }
    node.alternativeLanguagePressed = { [weak self] code in self?.activateLocalization(code) }
    self.displayNode = node
    self.displayNodeDidLoad()
}

func animateIn() {
    self.controllerNode.animateIn()
}

var animationSnapshot: UIView? { self.controllerNode.createAnimationSnapshot() }
var textSnaphot: UIView? { self.controllerNode.createTextSnapshot() }
```

Update `containerLayoutUpdated` to call node layout and set presentation data:
```swift
self.controllerNode.updatePresentationData(self.theme, strings: currentStrings)
self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: 0.0, transition: transition)
```

**Step 4: Run test to verify it passes**
Manual: splash loads, Start and language buttons work, transition snapshots still animate.

**Step 5: Commit**
Skip (user request).

## Task 6: Manual verification sweep

**Files:**
- None

**Step 1: Manual test checklist**
- Swipe across all 6 pages; dots update.
- Verify animations swap and only current page plays.
- Start button advances to phone entry.
- Suggested language button appears under Start with reduced prominence; works.
- Layout on small iPhones and iPad.
- Background/foreground pauses/resumes animations.

**Step 2: Commit**
Skip (user request).
