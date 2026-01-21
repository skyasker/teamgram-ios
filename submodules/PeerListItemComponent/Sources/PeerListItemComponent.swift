import UIKit
import ComponentFlow
import Display
import TelegramCore
import TelegramPresentationData
import AccountContext

public final class PeerListItemComponent: Component {
    public enum Style: Equatable {
        case compact
        case generic
    }
    
    public enum SelectionState: Equatable {
        case none
        case editing(isSelected: Bool, isTinted: Bool)
    }
    
    public enum SelectionPosition: Equatable {
        case left
        case right
    }
    
    public enum SubtitleAccessory: Equatable {
        case none
    }
    
    public enum RightAccessory: Equatable {
        case disclosure
    }
    
    public enum SubtitleColor: Equatable {
        case neutral
    }
    
    public struct Subtitle: Equatable {
        public let text: String
        public let color: SubtitleColor
        
        public init(text: String, color: SubtitleColor) {
            self.text = text
            self.color = color
        }
    }
    
    public struct Avatar: Equatable {
        public enum ClipStyle: Equatable {
            case round
            case roundedRect
        }
        
        public let icon: String
        public let color: UIColor
        public let clipStyle: ClipStyle
        
        public init(icon: String, color: UIColor, clipStyle: ClipStyle) {
            self.icon = icon
            self.color = color
            self.clipStyle = clipStyle
        }
    }
    
    public struct ExtractedTheme: Equatable {
        public let inset: CGFloat
        public let background: UIColor
        
        public init(inset: CGFloat, background: UIColor) {
            self.inset = inset
            self.background = background
        }
    }
    
    public enum InlineActionColor: Equatable {
        case neutral
        case destructive
    }
    
    public struct InlineAction: Equatable {
        public let id: AnyHashable
        public let title: String
        public let color: InlineActionColor
        public let action: () -> Void
        
        public init(id: AnyHashable, title: String, color: InlineActionColor, action: @escaping () -> Void) {
            self.id = id
            self.title = title
            self.color = color
            self.action = action
        }
        
        public static func ==(lhs: InlineAction, rhs: InlineAction) -> Bool {
            return lhs.id == rhs.id && lhs.title == rhs.title && lhs.color == rhs.color
        }
    }
    
    public struct InlineActionsState: Equatable {
        public let actions: [InlineAction]
        
        public init(actions: [InlineAction]) {
            self.actions = actions
        }
    }
    
    public struct TransitionHint {
        public let synchronousLoad: Bool
        
        public init(synchronousLoad: Bool) {
            self.synchronousLoad = synchronousLoad
        }
    }
    
    public let context: AccountContext
    public let theme: PresentationTheme
    public let strings: PresentationStrings
    public let style: Style
    public let sideInset: CGFloat
    public let title: String
    public let avatar: Avatar?
    public let avatarComponent: AnyComponent<Empty>?
    public let peer: EnginePeer?
    public let subtitle: Subtitle?
    public let subtitleComponent: AnyComponent<Empty>?
    public let subtitleAccessory: SubtitleAccessory
    public let presence: EnginePeer.Presence?
    public let rightAccessory: RightAccessory?
    public let selectionState: SelectionState
    public let selectionPosition: SelectionPosition
    public let isEnabled: Bool
    public let hasNext: Bool
    public let extractedTheme: ExtractedTheme?
    public let insets: UIEdgeInsets
    public let inlineActions: InlineActionsState?
    public let action: (EnginePeer, ContextGesture?, UIView?) -> Void
    public let contextAction: ((EnginePeer, UIView, ContextGesture) -> Void)?
    
    public init(
        context: AccountContext,
        theme: PresentationTheme,
        strings: PresentationStrings,
        style: Style,
        sideInset: CGFloat,
        title: String,
        avatar: Avatar? = nil,
        avatarComponent: AnyComponent<Empty>? = nil,
        peer: EnginePeer?,
        subtitle: Subtitle?,
        subtitleComponent: AnyComponent<Empty>? = nil,
        subtitleAccessory: SubtitleAccessory,
        presence: EnginePeer.Presence?,
        rightAccessory: RightAccessory? = nil,
        selectionState: SelectionState,
        selectionPosition: SelectionPosition = .left,
        isEnabled: Bool = true,
        hasNext: Bool,
        extractedTheme: ExtractedTheme? = nil,
        insets: UIEdgeInsets = .zero,
        action: @escaping (EnginePeer, ContextGesture?, UIView?) -> Void,
        inlineActions: InlineActionsState? = nil,
        contextAction: ((EnginePeer, UIView, ContextGesture) -> Void)? = nil
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.style = style
        self.sideInset = sideInset
        self.title = title
        self.avatar = avatar
        self.avatarComponent = avatarComponent
        self.peer = peer
        self.subtitle = subtitle
        self.subtitleComponent = subtitleComponent
        self.subtitleAccessory = subtitleAccessory
        self.presence = presence
        self.rightAccessory = rightAccessory
        self.selectionState = selectionState
        self.selectionPosition = selectionPosition
        self.isEnabled = isEnabled
        self.hasNext = hasNext
        self.extractedTheme = extractedTheme
        self.insets = insets
        self.inlineActions = inlineActions
        self.action = action
        self.contextAction = contextAction
    }
    
    public static func ==(lhs: PeerListItemComponent, rhs: PeerListItemComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.style != rhs.style {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.avatar != rhs.avatar {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.subtitleAccessory != rhs.subtitleAccessory {
            return false
        }
        if lhs.selectionState != rhs.selectionState {
            return false
        }
        if lhs.selectionPosition != rhs.selectionPosition {
            return false
        }
        if lhs.isEnabled != rhs.isEnabled {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        if lhs.extractedTheme != rhs.extractedTheme {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.inlineActions != rhs.inlineActions {
            return false
        }
        return true
    }
    
    public func makeView() -> UIView {
        return UIView()
    }
    
    public func update(view: UIView, availableSize: CGSize, state: EmptyComponentState, environment: Environment<Empty>, transition: ComponentTransition) -> CGSize {
        return CGSize(width: availableSize.width, height: 44.0)
    }
}
