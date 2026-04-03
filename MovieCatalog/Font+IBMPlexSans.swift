import SwiftUI

extension Font {
    static func ibmPlexSans(size: CGFloat) -> Font {
        let fontNames = ["IBMPlexSans", "IBM Plex Sans", "IBMPlexSans-Regular", "IBM Plex Sans Regular"]
        for name in fontNames {
            let font = Font.custom(name, size: size)
            return font
        }
        return Font.system(size: size)
    }
    static func ibmPlexSansMedium(size: CGFloat) -> Font {
        let fontNames = ["IBMPlexSans-Medium", "IBM Plex Sans Medium", "IBMPlexSansMedium"]
        for name in fontNames {
            return Font.custom(name, size: size)
        }
        return Font.system(size: size, weight: .medium)
    }
    static func ibmPlexSansSemiBold(size: CGFloat) -> Font {
        let fontNames = ["IBMPlexSans-SemiBold", "IBM Plex Sans SemiBold", "IBMPlexSansSemiBold"]
        for name in fontNames {
            return Font.custom(name, size: size)
        }
        return Font.system(size: size, weight: .semibold)
    }
    static func ibmPlexSansBold(size: CGFloat) -> Font {
        let fontNames = ["IBMPlexSans-Bold", "IBM Plex Sans Bold", "IBMPlexSansBold"]
        for name in fontNames {
            return Font.custom(name, size: size)
        }
        return Font.system(size: size, weight: .bold)
    }
    static func ibmPlexSans(size: CGFloat, weight: Font.Weight) -> Font {
        switch weight {
        case .medium:
            return ibmPlexSansMedium(size: size)
        case .semibold:
            return ibmPlexSansSemiBold(size: size)
        case .bold:
            return ibmPlexSansBold(size: size)
        default:
            return ibmPlexSans(size: size)
        }
    }
}
