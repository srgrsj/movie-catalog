import UIKit

extension UIFont {
    static func ibmPlexSans(size: CGFloat) -> UIFont {
        let fontNames = ["IBMPlexSans", "IBM Plex Sans", "IBMPlexSans-Regular", "IBM Plex Sans Regular"]
        for name in fontNames {
            if let font = UIFont(name: name, size: size) {
                return font
            }
        }
        return UIFont.systemFont(ofSize: size)
    }
    
    static func ibmPlexSansMedium(size: CGFloat) -> UIFont {
        let fontNames = ["IBMPlexSans-Medium", "IBM Plex Sans Medium", "IBMPlexSansMedium"]
        for name in fontNames {
            if let font = UIFont(name: name, size: size) {
                return font
            }
        }
        return UIFont.systemFont(ofSize: size, weight: .medium)
    }
    
    static func ibmPlexSansSemiBold(size: CGFloat) -> UIFont {
        let fontNames = ["IBMPlexSans-SemiBold", "IBM Plex Sans SemiBold", "IBMPlexSansSemiBold"]
        for name in fontNames {
            if let font = UIFont(name: name, size: size) {
                return font
            }
        }
        return UIFont.systemFont(ofSize: size, weight: .semibold)
    }
    
    static func ibmPlexSansBold(size: CGFloat) -> UIFont {
        let fontNames = ["IBMPlexSans-Bold", "IBM Plex Sans Bold", "IBMPlexSansBold"]
        for name in fontNames {
            if let font = UIFont(name: name, size: size) {
                return font
            }
        }
        return UIFont.boldSystemFont(ofSize: size)
    }
    
    static func ibmPlexSans(size: CGFloat, weight: UIFont.Weight) -> UIFont {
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

