import Foundation
import UIKit
import AsyncDisplayKit
import Display
import TelegramCore
import TelegramPresentationData
import AnimatedStickerNode
import TelegramAnimatedStickerNode
import SolidRoundedButtonNode
import Markdown

private let englishFallbackStrings: [String: String] = defaultPresentationStrings.primaryComponent.dict

private func englishFallbackString(for key: String) -> String {
    if let value = englishFallbackStrings[key], !value.isEmpty {
        return value
    }
    return key
}

private func localizedString(for key: String, strings: PresentationStrings, fallback: String) -> String {
    if let value = strings.primaryComponent.dict[key], !value.isEmpty {
        return value
    }
    if let value = strings.secondaryComponent?.dict[key], !value.isEmpty {
        return value
    }
    return fallback
}

private func introAttributedText(_ text: String, font: UIFont, boldFont: UIFont, color: UIColor) -> NSAttributedString {
    let body = MarkdownAttributeSet(font: font, textColor: color)
    let bold = MarkdownAttributeSet(font: boldFont, textColor: color)
    return parseMarkdownIntoAttributedString(text, attributes: MarkdownAttributes(body: body, bold: bold, link: body, linkAttribute: { _ in nil }), textAlignment: .center)
}

private struct IntroPageContent {
    let titleKey: String
    let textKey: String
    let animationName: String
}

private final class IntroPageNode: ASDisplayNode {
    private let titleNode: ImmediateTextNode
    private let textNode: ImmediateTextNode

    override init() {
        self.titleNode = ImmediateTextNode()
        self.titleNode.textAlignment = .center
        self.titleNode.maximumNumberOfLines = 2
        self.titleNode.truncationMode = .byWordWrapping
        self.titleNode.displaysAsynchronously = false
        self.titleNode.isUserInteractionEnabled = false

        self.textNode = ImmediateTextNode()
        self.textNode.textAlignment = .center
        self.textNode.maximumNumberOfLines = 0
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false

        super.init()

        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
    }

    func update(title: NSAttributedString, text: NSAttributedString) {
        self.titleNode.attributedText = title
        self.textNode.attributedText = text
    }

    func updateLayout(size: CGSize, titleSize: CGSize, textSize: CGSize, transition: ContainedViewLayoutTransition) {
        let spacing: CGFloat = 12.0
        let totalHeight = titleSize.height + spacing + textSize.height
        let startY = max(0.0, floor((size.height - totalHeight) / 2.0))

        let titleFrame = CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) / 2.0), y: startY), size: titleSize)
        let textFrame = CGRect(origin: CGPoint(x: floor((size.width - textSize.width) / 2.0), y: titleFrame.maxY + spacing), size: textSize)

        transition.updateFrame(node: self.titleNode, frame: titleFrame)
        transition.updateFrame(node: self.textNode, frame: textFrame)
    }

    func measureTitle(_ constrainedSize: CGSize) -> CGSize {
        return self.titleNode.updateLayout(constrainedSize)
    }

    func measureText(_ constrainedSize: CGSize) -> CGSize {
        return self.textNode.updateLayout(constrainedSize)
    }
}

final class AuthorizationSequenceSplashControllerNode: ASDisplayNode, ASScrollViewDelegate {
    private var theme: PresentationTheme
    private var strings: PresentationStrings
    private var reduceMotion: Bool

    private let contentContainerNode: ASDisplayNode
    private let animationContainerNode: ASDisplayNode
    private let scrollNode: ASScrollNode
    private let pageControlNode: PageControlNode
    private let startButton: SolidRoundedButtonNode
    private let alternativeLanguageButton: HighlightTrackingButtonNode
    private let alternativeLanguageTextNode: ImmediateTextNode

    private let pageContents: [IntroPageContent]
    private var pageNodes: [IntroPageNode] = []
    private var animationNodes: [AnimatedStickerNode] = []

    private var alternativeLanguageString: String?
    private var alternativeLanguageCode: String?

    private var isActive: Bool = false
    private var validLayout: (ContainerViewLayout, CGFloat)?
    private var currentPage: Int = 0
    private var scrollProgress: CGFloat = 0.0
#if DEBUG
    private var lastLoggedLayoutSize: CGSize = .zero
#endif

    var startPressed: (() -> Void)?
    var alternativeLanguagePressed: ((String) -> Void)?

    var isEnabled: Bool = true {
        didSet {
            if self.isEnabled != oldValue {
                self.startButton.isEnabled = self.isEnabled
                self.startButton.alpha = self.isEnabled ? 1.0 : 0.6
                if !self.alternativeLanguageButton.isHidden {
                    self.alternativeLanguageButton.isUserInteractionEnabled = self.isEnabled
                    self.alternativeLanguageButton.alpha = self.isEnabled ? 0.7 : 0.4
                }
            }
        }
    }

    init(theme: PresentationTheme, strings: PresentationStrings = defaultPresentationStrings, reduceMotion: Bool) {
        self.theme = theme
        self.strings = strings
        self.reduceMotion = reduceMotion

        self.contentContainerNode = ASDisplayNode()
        self.animationContainerNode = ASDisplayNode()

        self.scrollNode = ASScrollNode()

        self.pageControlNode = PageControlNode(dotColor: theme.list.itemAccentColor, inactiveDotColor: theme.intro.dotColor)

        self.startButton = SolidRoundedButtonNode(title: localizedString(for: "Tour.StartButton", strings: strings, fallback: englishFallbackString(for: "Tour.StartButton")), theme: SolidRoundedButtonTheme(theme: theme), height: 50.0, cornerRadius: 13.0, gloss: true)

        self.alternativeLanguageButton = HighlightTrackingButtonNode()
        self.alternativeLanguageTextNode = ImmediateTextNode()
        self.alternativeLanguageTextNode.displaysAsynchronously = false
        self.alternativeLanguageTextNode.isUserInteractionEnabled = false

        self.pageContents = [
            IntroPageContent(titleKey: "Tour.Title1", textKey: "Tour.Text1", animationName: "IntroMessage"),
            IntroPageContent(titleKey: "Tour.Title2", textKey: "Tour.Text2", animationName: "IntroPhone"),
            IntroPageContent(titleKey: "Tour.Title6", textKey: "Tour.Text6", animationName: "IntroFragment"),
            IntroPageContent(titleKey: "Tour.Title3", textKey: "Tour.Text3", animationName: "IntroPassword"),
            IntroPageContent(titleKey: "Tour.Title4", textKey: "Tour.Text4", animationName: "IntroMail"),
            IntroPageContent(titleKey: "Tour.Title5", textKey: "Tour.Text5", animationName: "IntroLetter"),
        ]

        super.init()

        self.setViewBlock({
            return UITracingLayerView()
        })

        self.backgroundColor = theme.list.plainBackgroundColor
        self.view.disablesInteractiveTransitionGestureRecognizer = true

        self.contentContainerNode.addSubnode(self.scrollNode)
        self.contentContainerNode.addSubnode(self.pageControlNode)

        self.addSubnode(self.animationContainerNode)
        self.addSubnode(self.contentContainerNode)
        self.addSubnode(self.startButton)
        self.addSubnode(self.alternativeLanguageButton)
        self.alternativeLanguageButton.addSubnode(self.alternativeLanguageTextNode)

        self.alternativeLanguageButton.isHidden = true
        self.alternativeLanguageButton.alpha = 0.7

        self.alternativeLanguageButton.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.alternativeLanguageButton.alpha = 0.4
            } else {
                self.alternativeLanguageButton.alpha = self.isEnabled ? 0.7 : 0.4
            }
        }

        self.startButton.pressed = { [weak self] in
            self?.startPressed?()
        }
        self.alternativeLanguageButton.addTarget(self, action: #selector(self.alternativeLanguageTapped), forControlEvents: .touchUpInside)

        self.pageNodes = self.pageContents.map { _ in
            let node = IntroPageNode()
            self.scrollNode.addSubnode(node)
            return node
        }

        self.animationNodes = self.pageContents.map { content in
            let node = DefaultAnimatedStickerNodeImpl()
            node.setup(source: AnimatedStickerNodeLocalFileSource(name: content.animationName), width: 320, height: 320, playbackMode: .loop, mode: .direct(cachePathPrefix: nil))
            node.visibility = false
            node.isHidden = true
            self.animationContainerNode.addSubnode(node)
            return node
        }

        self.pageControlNode.pagesCount = self.pageContents.count
        self.pageControlNode.setPage(0)

        self.updatePresentationData(theme: theme, strings: strings, reduceMotion: reduceMotion)
    }

    override func didLoad() {
        super.didLoad()

        self.scrollNode.view.isPagingEnabled = true
        self.scrollNode.view.showsHorizontalScrollIndicator = false
        self.scrollNode.view.showsVerticalScrollIndicator = false
        self.scrollNode.view.bounces = true
        self.scrollNode.view.alwaysBounceVertical = false
        self.scrollNode.view.alwaysBounceHorizontal = true
        self.scrollNode.view.disablesInteractiveTransitionGestureRecognizer = true
        if #available(iOS 11.0, *) {
            self.scrollNode.view.contentInsetAdjustmentBehavior = .never
        }
        self.scrollNode.view.delegate = self.wrappedScrollViewDelegate
    }

    func updatePresentationData(theme: PresentationTheme, strings: PresentationStrings, reduceMotion: Bool) {
        self.theme = theme
        self.strings = strings
        self.reduceMotion = reduceMotion

        self.backgroundColor = theme.list.plainBackgroundColor
        self.pageControlNode.dotColor = theme.list.itemAccentColor
        self.pageControlNode.inactiveDotColor = theme.intro.dotColor

        self.startButton.updateTheme(SolidRoundedButtonTheme(theme: theme))
        self.startButton.title = localizedString(for: "Tour.StartButton", strings: strings, fallback: englishFallbackString(for: "Tour.StartButton"))

        self.updateAlternativeLanguageText()
        self.updatePageTexts()

        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }

    func updateSuggestedLocalization(_ info: SuggestedLocalizationInfo?) {
        self.alternativeLanguageCode = nil
        self.alternativeLanguageString = nil

        if let info, let available = info.availableLocalizations.first, available.languageCode != "en" {
            var continueWithLanguageString: String = "Continue"
            for entry in info.extractedEntries {
                if case let .string(key, value) = entry, key == "Login.ContinueWithLocalization" {
                    continueWithLanguageString = value
                    break
                }
            }
            self.alternativeLanguageString = continueWithLanguageString
            self.alternativeLanguageCode = available.languageCode
            self.alternativeLanguageButton.isHidden = false
        } else {
            self.alternativeLanguageButton.isHidden = true
        }

        self.updateAlternativeLanguageText()

        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }

    func setIsActive(_ active: Bool) {
        if self.isActive == active {
            return
        }
        self.isActive = active
        self.updateAnimationVisibility(progress: self.scrollProgress)
    }

    func animateIn() {
        self.animationContainerNode.layer.animateScale(from: 0.3, to: 1.0, duration: 0.3)
        self.contentContainerNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        self.startButton.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        if !self.alternativeLanguageButton.isHidden {
            self.alternativeLanguageButton.layer.animateAlpha(from: 0.0, to: self.alternativeLanguageButton.alpha, duration: 0.3)
        }
    }

    func createAnimationSnapshot() -> UIView? {
        guard self.currentPage >= 0 && self.currentPage < self.animationNodes.count else {
            return nil
        }
        let node = self.animationNodes[self.currentPage]
        guard let snapshotView = node.view.snapshotView(afterScreenUpdates: false) else {
            return nil
        }
        snapshotView.frame = node.view.convert(node.bounds, to: self.view)
        return snapshotView
    }

    func createTextSnapshot() -> UIView? {
        guard let snapshotView = self.contentContainerNode.view.snapshotView(afterScreenUpdates: false) else {
            return nil
        }
        snapshotView.frame = self.contentContainerNode.view.convert(self.contentContainerNode.bounds, to: self.view)
        return snapshotView
    }

    var startButtonFrame: CGRect {
        return self.startButton.frame
    }

    var startButtonTitle: String {
        return self.startButton.title ?? ""
    }

    func containerLayoutUpdated(_ layout: ContainerViewLayout, navigationBarHeight: CGFloat, transition: ContainedViewLayoutTransition) {
        self.validLayout = (layout, navigationBarHeight)

        let width = layout.size.width
        var insets = layout.insets(options: [.statusBar])
        insets.top += navigationBarHeight

        let bottomInset = layout.insets(options: []).bottom
        let bottomPadding: CGFloat = 24.0
        let startButtonHeight: CGFloat = 50.0
        let altSpacing: CGFloat = 12.0

        let startButtonWidth = min(430.0, width - 48.0)
        let startButtonX = floor((width - startButtonWidth) / 2.0)

        var altButtonFrame = CGRect.zero
        if !self.alternativeLanguageButton.isHidden, self.alternativeLanguageTextNode.attributedText != nil {
            let altSize = self.alternativeLanguageTextNode.measure(CGSize(width: width - 40.0, height: CGFloat.greatestFiniteMagnitude))
            let altX = floor((width - altSize.width) / 2.0)
            let altY = layout.size.height - bottomInset - bottomPadding - altSize.height
            altButtonFrame = CGRect(origin: CGPoint(x: altX, y: altY), size: altSize)
            transition.updateFrame(node: self.alternativeLanguageButton, frame: altButtonFrame)
            transition.updateFrame(node: self.alternativeLanguageTextNode, frame: CGRect(origin: .zero, size: altSize))
        } else {
            self.alternativeLanguageButton.frame = .zero
        }

        let startButtonY: CGFloat
        if altButtonFrame != .zero {
            startButtonY = altButtonFrame.minY - altSpacing - startButtonHeight
        } else {
            startButtonY = layout.size.height - bottomInset - bottomPadding - startButtonHeight
        }

        let startButtonFrame = CGRect(x: startButtonX, y: startButtonY, width: startButtonWidth, height: startButtonHeight)
        transition.updateFrame(node: self.startButton, frame: startButtonFrame)
        let _ = self.startButton.updateLayout(width: startButtonWidth, transition: transition)

        let contentBottom = startButtonFrame.minY - 16.0
        let contentBounds = CGRect(origin: CGPoint(x: 0.0, y: insets.top), size: CGSize(width: width, height: max(0.0, contentBottom - insets.top)))

        let titleFont: UIFont
        if width > 360.0 {
            titleFont = Font.semibold(32.0)
        } else {
            titleFont = Font.semibold(28.0)
        }
        let textFont = Font.regular(17.0)
        let boldTextFont = Font.semibold(17.0)

        let textConstrainedSize = CGSize(width: width - 48.0, height: CGFloat.greatestFiniteMagnitude)
        var maxTextHeight: CGFloat = 0.0
        var titleSizes: [CGSize] = []
        var textSizes: [CGSize] = []

        for (index, content) in self.pageContents.enumerated() {
            let titleString = localizedString(for: content.titleKey, strings: self.strings, fallback: englishFallbackString(for: content.titleKey))
            let textString = localizedString(for: content.textKey, strings: self.strings, fallback: englishFallbackString(for: content.textKey))

            let titleAttr = NSAttributedString(string: titleString, font: titleFont, textColor: self.theme.list.itemPrimaryTextColor, paragraphAlignment: .center)
            let textAttr = introAttributedText(textString, font: textFont, boldFont: boldTextFont, color: self.theme.list.itemSecondaryTextColor)

            let pageNode = self.pageNodes[index]
            pageNode.update(title: titleAttr, text: textAttr)

            let titleSize = pageNode.measureTitle(textConstrainedSize)
            let textSize = pageNode.measureText(textConstrainedSize)

            titleSizes.append(titleSize)
            textSizes.append(textSize)

            let total = titleSize.height + 12.0 + textSize.height
            maxTextHeight = max(maxTextHeight, total)
        }

        let maxAnimationSide: CGFloat
        if case .regular = layout.metrics.widthClass {
            maxAnimationSide = min(260.0, width * 0.45)
        } else {
            maxAnimationSide = min(220.0, width * 0.6)
        }

        let minAnimationSide: CGFloat = 160.0
        let pageControlSize = self.pageControlNode.calculateSizeThatFits(CGSize(width: width, height: 20.0))

        var animationSide = maxAnimationSide
        let spacingAfterAnimation: CGFloat = 12.0
        let spacingAfterScroll: CGFloat = 12.0

        var requiredHeight = animationSide + spacingAfterAnimation + maxTextHeight + spacingAfterScroll + pageControlSize.height
        if requiredHeight > contentBounds.height {
            let overflow = requiredHeight - contentBounds.height
            animationSide = max(minAnimationSide, animationSide - overflow)
        }

        requiredHeight = animationSide + spacingAfterAnimation + maxTextHeight + spacingAfterScroll + pageControlSize.height
        let verticalOffset = max(0.0, floor((contentBounds.height - requiredHeight) / 2.0))
        let animationFrame = CGRect(origin: CGPoint(x: floor((width - animationSide) / 2.0), y: contentBounds.minY + verticalOffset), size: CGSize(width: animationSide, height: animationSide))
        transition.updateFrame(node: self.animationContainerNode, frame: animationFrame)

        for node in self.animationNodes {
            transition.updateFrame(node: node, frame: CGRect(origin: .zero, size: animationFrame.size))
            node.updateLayout(size: animationFrame.size)
        }

        let scrollY = animationFrame.maxY + spacingAfterAnimation
        let availableScrollHeight = max(0.0, contentBounds.maxY - scrollY - spacingAfterScroll - pageControlSize.height)
        let scrollHeight = availableScrollHeight

        let scrollFrame = CGRect(x: 0.0, y: scrollY, width: width, height: scrollHeight)
        transition.updateFrame(node: self.scrollNode, frame: scrollFrame)
        self.scrollNode.view.contentSize = CGSize(width: CGFloat(self.pageNodes.count) * scrollFrame.width, height: scrollFrame.height)
        self.scrollNode.view.contentOffset = CGPoint(x: CGFloat(self.currentPage) * scrollFrame.width, y: 0.0)

        for (index, pageNode) in self.pageNodes.enumerated() {
            let pageFrame = CGRect(x: CGFloat(index) * scrollFrame.width, y: 0.0, width: scrollFrame.width, height: scrollFrame.height)
            transition.updateFrame(node: pageNode, frame: pageFrame)
            if index < titleSizes.count, index < textSizes.count {
                pageNode.updateLayout(size: pageFrame.size, titleSize: titleSizes[index], textSize: textSizes[index], transition: transition)
            }
        }

        let pageControlFrame = CGRect(x: 0.0, y: scrollFrame.maxY + spacingAfterScroll, width: width, height: pageControlSize.height)
        transition.updateFrame(node: self.pageControlNode, frame: pageControlFrame)

        transition.updateFrame(node: self.contentContainerNode, frame: CGRect(origin: .zero, size: layout.size))

        self.updateAnimationVisibility(progress: self.scrollProgress)

#if DEBUG
        if self.lastLoggedLayoutSize != layout.size {
            self.lastLoggedLayoutSize = layout.size
            let firstTitleSize = titleSizes.first ?? .zero
            let firstTextSize = textSizes.first ?? .zero
            let firstPageFrame = self.pageNodes.first?.frame ?? .zero
            let firstTitleFrame = self.pageNodes.first?.subnodes?.first?.frame ?? .zero
            let firstTextFrame = self.pageNodes.first?.subnodes?.dropFirst().first?.frame ?? .zero
            let scrollBounds = self.scrollNode.view.bounds.size
            let scrollContent = self.scrollNode.view.contentSize
            let scrollOffset = self.scrollNode.view.contentOffset
            print("[SplashIntro] layout=\(layout.size) insetsTop=\(insets.top) startButton=\(startButtonFrame) contentBounds=\(contentBounds) maxTextHeight=\(maxTextHeight) animationSide=\(animationSide) scrollFrame=\(scrollFrame) scrollBounds=\(scrollBounds) contentSize=\(scrollContent) offset=\(scrollOffset) pageCount=\(self.pageNodes.count) titleSize=\(firstTitleSize) textSize=\(firstTextSize) pageFrame=\(firstPageFrame) titleFrame=\(firstTitleFrame) textFrame=\(firstTextFrame)")
        }
#endif
    }

    private func updatePageTexts() {
        let titleFont: UIFont
        if let layout = self.validLayout?.0, layout.size.width > 360.0 {
            titleFont = Font.semibold(32.0)
        } else {
            titleFont = Font.semibold(28.0)
        }
        let textFont = Font.regular(17.0)
        let boldTextFont = Font.semibold(17.0)

        for (index, content) in self.pageContents.enumerated() {
            let titleString = localizedString(for: content.titleKey, strings: self.strings, fallback: englishFallbackString(for: content.titleKey))
            let textString = localizedString(for: content.textKey, strings: self.strings, fallback: englishFallbackString(for: content.textKey))

            let titleAttr = NSAttributedString(string: titleString, font: titleFont, textColor: self.theme.list.itemPrimaryTextColor, paragraphAlignment: .center)
            let textAttr = introAttributedText(textString, font: textFont, boldFont: boldTextFont, color: self.theme.list.itemSecondaryTextColor)

            if index < self.pageNodes.count {
                self.pageNodes[index].update(title: titleAttr, text: textAttr)
            }
        }
    }

    private func updateAlternativeLanguageText() {
        guard let text = self.alternativeLanguageString else {
            self.alternativeLanguageTextNode.attributedText = nil
            self.alternativeLanguageButton.isHidden = true
            return
        }

        self.alternativeLanguageTextNode.attributedText = NSAttributedString(string: text, font: Font.regular(16.0), textColor: self.theme.list.itemSecondaryTextColor, paragraphAlignment: .center)
        self.alternativeLanguageButton.accessibilityLabel = text
        self.alternativeLanguageButton.isHidden = false
        self.alternativeLanguageButton.isUserInteractionEnabled = self.isEnabled
        self.alternativeLanguageButton.alpha = self.isEnabled ? 0.7 : 0.4
    }

    private func updateAnimationVisibility(progress: CGFloat? = nil) {
        guard self.isActive else {
            for node in self.animationNodes {
                node.alpha = 0.0
                node.transform = CATransform3DIdentity
                node.visibility = false
                node.isHidden = true
            }
            return
        }

        let count = self.animationNodes.count
        if count == 0 {
            return
        }

        let effectiveProgress = min(max(progress ?? CGFloat(self.currentPage), 0.0), CGFloat(count - 1))
        let leftIndex = Int(floor(effectiveProgress))
        let rightIndex = min(leftIndex + 1, count - 1)
        let fraction = effectiveProgress - CGFloat(leftIndex)

        let minScale: CGFloat = 0.67
        let maxScale: CGFloat = 1.0
        let maxTranslate: CGFloat = 64.0

        for (index, node) in self.animationNodes.enumerated() {
            var alpha: CGFloat = 0.0
            var scale: CGFloat = 1.0
            var translateX: CGFloat = 0.0
            if index == leftIndex {
                alpha = 1.0 - fraction
                scale = maxScale - (maxScale - minScale) * fraction
                translateX = -maxTranslate * fraction
            }
            if rightIndex != leftIndex && index == rightIndex {
                if fraction > alpha {
                    alpha = fraction
                }
                scale = minScale + (maxScale - minScale) * fraction
                translateX = maxTranslate * (1.0 - fraction)
            }
            let visible = alpha > 0.001
            node.alpha = alpha
            if visible {
                if self.reduceMotion {
                    node.transform = CATransform3DIdentity
                } else {
                    let transform = CATransform3DTranslate(CATransform3DMakeScale(scale, scale, 1.0), translateX, 0.0, 0.0)
                    node.transform = transform
                }
            } else {
                node.transform = CATransform3DIdentity
            }
            node.visibility = visible
            node.isHidden = !visible
        }
    }

    @objc private func alternativeLanguageTapped() {
        if let code = self.alternativeLanguageCode {
            self.alternativeLanguagePressed?(code)
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageWidth = max(scrollView.bounds.width, 1.0)
        let progress = scrollView.contentOffset.x / pageWidth
        self.scrollProgress = progress
        self.pageControlNode.setPage(progress)
        self.updateAnimationVisibility(progress: progress)
        let rawPage = Int(round(progress))
        let page = max(0, min(self.pageNodes.count - 1, rawPage))
        if page != self.currentPage {
            self.currentPage = page
        }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        self.syncScrollState(scrollView)
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            self.syncScrollState(scrollView)
        }
    }

    private func syncScrollState(_ scrollView: UIScrollView) {
        let pageWidth = max(scrollView.bounds.width, 1.0)
        let progress = scrollView.contentOffset.x / pageWidth
        let page = max(0, min(self.pageNodes.count - 1, Int(round(progress))))
        self.currentPage = page
        self.scrollProgress = CGFloat(page)
        self.pageControlNode.setPage(CGFloat(page))
        self.updateAnimationVisibility(progress: CGFloat(page))
    }
}
