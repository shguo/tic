import AppKit
import ObjectiveC
import SwiftUI

/// 把日历弹窗所在的 `MenuBarExtra` 宿主窗口登记给 `MenuBarPopoverPin`。
struct MenuBarWindowPinner: NSViewRepresentable {
    func makeNSView(context: Context) -> HostView { HostView() }
    func updateNSView(_ nsView: HostView, context: Context) {}

    final class HostView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            MenuBarPopoverPin.register(window)
        }
    }
}

/// 「钉住」日历弹窗：钉住时点击其他应用 / 桌面不收起弹窗。
///
/// `MenuBarExtra(.window)` 没有公开 API 控制收起行为。
///
/// 优先在 `NSStatusItemExpandedInterfaceSession` 层拦截收起：
/// - SwiftUI 的 `WindowMenuBarExtraBehavior` 依赖 `NSStatusItemExpandedInterfaceSession` 监听窗外点击；
///   会话一旦结束，SwiftUI 会先调用 `NSHostingView.updateRemovedState()` 与切换 `scenePhase` 再 `orderOut:`。
///   如果只拦 `orderWindow(.out, relativeTo:)`，视图已被标为 removed，较新 macOS 上 `LazyVGrid` / `LazyVStack`
///   （主日历与后续节日列表）会立刻被回收消失，且会话与事件监听都已拆除，取消钉住后点击窗外也不会再收起。
/// - 直接拦下 `NSStatusItemExpandedInterfaceSession._cancelForReason:`（窗外点击 / 桌面点击 / 其他窗口抢焦点），
///   同时配合 `NSStatusItem._endExpandedInterfaceSession:animate:` 放行用户点击状态栏图标的主动收起，以及放行 Esc：
///   钉住期间会话与 SwiftUI 状态始终保持同步，内容不消失；取消钉住后点击窗外立即照常收起。
/// - 若未来系统移除了上述私有类/方法，自动回退到原先的 `orderWindow:relativeTo:` 挂钩。
///
/// 注意：回退路径不能把窗口实例的 isa 换成动态子类——该窗口已被 KVO 换成 `NSKVONotifying_` 子类，再换会崩溃；
/// 所以挂钩在真实类（跳过 KVO 子类）上，并只对登记的弹窗窗口生效。
@MainActor
enum MenuBarPopoverPin {
    private static weak var popoverWindow: NSWindow?
    private static var hasInstalledSessionHooks = false
    private static var sessionHooksActive = false
    /// 正在执行 `_cancelForReason:` 的原实现（避免把会话自身触发的 `_endExpandedInterfaceSession:` 误判为状态栏主动关闭）。
    private static var isInsideSessionCancel = false
    /// 正在由 `NSStatusItem` 主动结束会话（例如用户再次点击状态栏图标）。
    private static var isEndingFromStatusItem = false

    // MARK: - Fallback state (仅会话挂钩不可用时启用)
    private static var hookedWindowClasses = Set<String>()
    /// 已拦下一次收起：窗口仍可见，但 SwiftUI 认为弹窗已关闭。
    private static var hasSuppressedDismissal = false
    /// 放行下一次收起（由本类主动触发的关闭）。
    private static var allowsNextDismissal = false

    static var isPinned: Bool {
        UserDefaults.standard.bool(forKey: AppSettings.popoverPinnedKey)
    }

    static func register(_ window: NSWindow) {
        popoverWindow = window
        if !hasInstalledSessionHooks {
            hasInstalledSessionHooks = true
            sessionHooksActive = installSessionHooks()
        }
        if !sessionHooksActive {
            hookOrderWindow(of: window)
        }
    }

    /// 钉住状态切换后调用。
    /// - 会话挂钩生效时，SwiftUI 与会话始终保持同步，无需额外操作；
    /// - 仅回退路径下，取消钉住时若之前拦过收起，需让 SwiftUI 重新认为弹窗处于打开状态。
    static func pinStateDidChange() {
        guard !sessionHooksActive else { return }
        guard !isPinned, hasSuppressedDismissal, popoverWindow?.isVisible == true else { return }
        hasSuppressedDismissal = false
        statusItemButton()?.performClick(nil)
    }

    /// 判定是否应拦截本次 `NSStatusItemExpandedInterfaceSession` 取消。
    static func shouldBlockSessionCancel(
        isPinned: Bool,
        isPopoverVisible: Bool,
        isEndingFromStatusItem: Bool,
        reason: String?,
        isUserCloseEvent: Bool
    ) -> Bool {
        guard isPinned, isPopoverVisible else { return false }
        if isEndingFromStatusItem { return false }
        if reason == "dealloc" { return false }
        if isUserCloseEvent { return false }
        return true
    }

    // MARK: - Session Hooks (Primary)

    private typealias CancelForReasonIMP = @convention(c) (AnyObject, Selector, UnsafePointer<CChar>?) -> Void
    private typealias EndSessionIMP = @convention(c) (AnyObject, Selector, Bool, Bool) -> Void

    private static func installSessionHooks() -> Bool {
        guard
            let sessionClass: AnyClass = NSClassFromString("NSStatusItemExpandedInterfaceSession"),
            let statusItemClass: AnyClass = NSClassFromString("NSStatusItem")
        else {
            return false
        }

        let cancelSelector = NSSelectorFromString("_cancelForReason:")
        let endSelector = NSSelectorFromString("_endExpandedInterfaceSession:animate:")

        guard
            let cancelMethod = class_getInstanceMethod(sessionClass, cancelSelector),
            let endMethod = class_getInstanceMethod(statusItemClass, endSelector),
            isCompatibleCancelMethod(cancelMethod),
            isCompatibleEndSessionMethod(endMethod)
        else {
            return false
        }

        hookCancelForReason(on: sessionClass, selector: cancelSelector, method: cancelMethod)
        hookEndExpandedInterfaceSession(on: statusItemClass, selector: endSelector, method: endMethod)
        return true
    }

    /// 校验 `_cancelForReason:` 签名为 `void (id, SEL, const char *)`，防止系统升级改签名导致 ABI 不匹配。
    private static func isCompatibleCancelMethod(_ method: Method) -> Bool {
        guard method_getNumberOfArguments(method) == 3,
              let rawEncoding = method_getTypeEncoding(method)
        else { return false }
        let encoding = String(cString: rawEncoding)
        return encoding.hasPrefix("v") && encoding.contains("*")
    }

    /// 校验 `_endExpandedInterfaceSession:animate:` 签名为 `void (id, SEL, BOOL, BOOL)`。
    private static func isCompatibleEndSessionMethod(_ method: Method) -> Bool {
        guard method_getNumberOfArguments(method) == 4,
              let rawEncoding = method_getTypeEncoding(method)
        else { return false }
        let encoding = String(cString: rawEncoding)
        guard encoding.hasPrefix("v") else { return false }
        // 去掉 `v...@0:8` 头部，后续两个参数不应包含对象类型 `@`。
        guard let colonRange = encoding.range(of: ":") else { return false }
        let argsPart = encoding[colonRange.upperBound...]
        return !argsPart.contains("@") && (argsPart.contains("B") || argsPart.contains("c"))
    }

    private static func hookCancelForReason(on cls: AnyClass, selector: Selector, method: Method) {
        let originalIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, UnsafePointer<CChar>?) -> Void = { object, reason in
            let callOriginal = {
                unsafeBitCast(originalIMP, to: CancelForReasonIMP.self)(object, selector, reason)
            }
            guard Thread.isMainThread else {
                callOriginal()
                return
            }
            MainActor.assumeIsolated {
                let reasonString = reason.map { String(cString: $0) }
                let visible = popoverWindow?.isVisible == true
                if shouldBlockSessionCancel(
                    isPinned: isPinned,
                    isPopoverVisible: visible,
                    isEndingFromStatusItem: isEndingFromStatusItem,
                    reason: reasonString,
                    isUserCloseEvent: isUserCloseEvent(NSApp.currentEvent)
                ) {
                    return
                }
                let previous = isInsideSessionCancel
                isInsideSessionCancel = true
                defer { isInsideSessionCancel = previous }
                callOriginal()
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
    }

    private static func hookEndExpandedInterfaceSession(on cls: AnyClass, selector: Selector, method: Method) {
        let originalIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, Bool, Bool) -> Void = { object, flag, animate in
            let callOriginal = {
                unsafeBitCast(originalIMP, to: EndSessionIMP.self)(object, selector, flag, animate)
            }
            guard Thread.isMainThread else {
                callOriginal()
                return
            }
            MainActor.assumeIsolated {
                // 非 `_cancelForReason:` 触发的直接调用（如点击状态栏图标 `_performOneShotAction:` 或 `_uninstall`）：
                // 标记后放行内部随后调用的 `[session cancel]`。
                guard !isInsideSessionCancel else {
                    callOriginal()
                    return
                }
                let previous = isEndingFromStatusItem
                isEndingFromStatusItem = true
                defer { isEndingFromStatusItem = previous }
                callOriginal()
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
    }

    // MARK: - Window Hook (Fallback)

    private typealias OrderWindowIMP = @convention(c) (AnyObject, Selector, Int, Int) -> Void

    private static func hookOrderWindow(of window: NSWindow) {
        guard var cls: AnyClass = object_getClass(window) else { return }
        while NSStringFromClass(cls).hasPrefix("NSKVONotifying_"), let superclass = class_getSuperclass(cls) {
            cls = superclass
        }
        let className = NSStringFromClass(cls)
        guard !hookedWindowClasses.contains(className) else { return }
        hookedWindowClasses.insert(className)

        let selector = NSSelectorFromString("orderWindow:relativeTo:")
        guard let method = class_getInstanceMethod(cls, selector) else { return }
        let ownsMethod = classOwnsMethod(cls, selector)
        let originalIMP = method_getImplementation(method)
        let superclass: AnyClass? = class_getSuperclass(cls)

        let block: @convention(block) (AnyObject, Int, Int) -> Void = { object, place, otherWindow in
            let callOriginal = {
                // 类本身没有实现时，每次按父类当前实现转发，避免固化挂钩时刻的 IMP。
                let imp = ownsMethod ? originalIMP : superclass.flatMap { class_getMethodImplementation($0, selector) } ?? originalIMP
                unsafeBitCast(imp, to: OrderWindowIMP.self)(object, selector, place, otherWindow)
            }
            MainActor.assumeIsolated {
                handleOrderWindow(object, place: place, callOriginal: callOriginal)
            }
        }
        let newIMP = imp_implementationWithBlock(block)
        if ownsMethod {
            method_setImplementation(method, newIMP)
        } else {
            class_addMethod(cls, selector, newIMP, method_getTypeEncoding(method))
        }
    }

    private static func handleOrderWindow(_ object: AnyObject, place: Int, callOriginal: () -> Void) {
        guard let window = popoverWindow, object === window else {
            callOriginal()
            return
        }

        if place == NSWindow.OrderingMode.out.rawValue {
            if allowsNextDismissal || !isPinned || !window.isVisible || isUserCloseEvent(NSApp.currentEvent) {
                allowsNextDismissal = false
                hasSuppressedDismissal = false
                callOriginal()
            } else {
                hasSuppressedDismissal = true
            }
            return
        }

        // 显示弹窗。
        let wasSuppressed = hasSuppressedDismissal
        hasSuppressedDismissal = false
        callOriginal()
        if wasSuppressed, isStatusItemEvent(NSApp.currentEvent) {
            // 窗口一直钉在屏幕上，用户点状态栏图标的本意是关闭：等 SwiftUI 完成「显示」后再切换一次。
            DispatchQueue.main.async {
                allowsNextDismissal = true
                statusItemButton()?.performClick(nil)
                allowsNextDismissal = false
            }
        }
    }

    // MARK: - Helpers

    /// 点击状态栏图标或在弹窗内按 Esc：即使钉住也允许关闭。
    private static func isUserCloseEvent(_ event: NSEvent?) -> Bool {
        guard let event else { return false }
        if event.type == .keyDown, event.keyCode == 53 {
            return event.window == nil || event.window === popoverWindow
        }
        return isStatusItemEvent(event)
    }

    private static func isStatusItemEvent(_ event: NSEvent?) -> Bool {
        guard let event, let window = event.window else { return false }
        switch event.type {
        case .leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp:
            return isStatusBarWindow(window)
        default:
            return false
        }
    }

    private static func isStatusBarWindow(_ window: NSWindow) -> Bool {
        NSStringFromClass(type(of: window)).contains("NSStatusBarWindow")
    }

    private static func statusItemButton() -> NSButton? {
        for window in NSApp.windows where isStatusBarWindow(window) {
            if let button = firstButton(in: window.contentView) {
                return button
            }
        }
        return nil
    }

    private static func firstButton(in view: NSView?) -> NSButton? {
        guard let view else { return nil }
        if let button = view as? NSButton { return button }
        for subview in view.subviews {
            if let button = firstButton(in: subview) { return button }
        }
        return nil
    }

    private static func classOwnsMethod(_ cls: AnyClass, _ selector: Selector) -> Bool {
        var count: UInt32 = 0
        guard let list = class_copyMethodList(cls, &count) else { return false }
        defer { free(list) }
        return (0..<Int(count)).contains { method_getName(list[$0]) == selector }
    }
}
