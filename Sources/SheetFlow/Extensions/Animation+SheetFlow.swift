import SwiftUI

public extension Animation {
    /// Default SheetFlow spring used across presentation and snapping.
    static var sheetFlow: Animation {
        SheetAnimationConfig.default.spring
    }

    static var sheetFlowSnappy: Animation {
        SheetAnimationConfig.snappy.spring
    }

    static var sheetFlowGentle: Animation {
        SheetAnimationConfig.gentle.spring
    }
}
