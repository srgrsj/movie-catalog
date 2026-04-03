import UIKit
import SnapKit

class RatingView: UIView {
    
    private let label = UILabel()
    
    var value: Double = 0.0 {
        didSet {
            updateAppearance()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        updateAppearance()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
        updateAppearance()
    }
    
    private func setupView() {
        layer.masksToBounds = true
        
        label.font = .ibmPlexSansMedium(size: 16)
        label.textColor = .white
        label.textAlignment = .center
        
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
        
        addSubview(label)
        label.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2.0
    }
    
    private func updateAppearance() {
        let clamped = max(0.0, min(10.0, value))
        label.text = String(format: "%.1f", clamped)
        
        let t = CGFloat(clamped / 10.0)
        
        let red = (1.0 - t)
        let green = t
        backgroundColor = UIColor(red: red, green: green, blue: 0, alpha: 1)
    }
}
