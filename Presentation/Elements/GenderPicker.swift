import UIKit
import SnapKit

class GenderPickerView: UIView {
    
    
    // MARK: - Properties
    var selectedGender: String? {
        didSet { updateButtonAppearance() }
    }
    
    private let accent = UIColor(named: "Accent")
    private let gray = UIColor(named: "Gray")
    
    // MARK: - UI Elements
    private let maleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Мужчина", for: .normal)
        button.titleLabel?.font = UIFont.ibmPlexSansMedium(size: 14)
        button.layer.cornerRadius = 8
        button.tag = 0
        return button
    }()
    
    private let femaleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Женщина", for: .normal)
        button.titleLabel?.font = UIFont.ibmPlexSansMedium(size: 14)
        button.layer.cornerRadius = 8
        button.tag = 1
        return button
    }()
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupConstraints()
        updateButtonAppearance()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setupConstraints()
        updateButtonAppearance()
    }
    
    // MARK: - Setup
    private func setupUI() {
        addSubview(maleButton)
        addSubview(femaleButton)
        
        [maleButton, femaleButton].forEach { b in
            b.addTarget(self, action: #selector(genderButtonTapped(_:)), for: .touchUpInside)
            b.backgroundColor = .clear
            b.layer.borderWidth = 1
            b.layer.borderColor = gray?.cgColor
            b.layer.masksToBounds = true
        }
        
        maleButton.layer.cornerRadius = 8
        maleButton.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
        
        femaleButton.layer.cornerRadius = 8
        femaleButton.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        
        isAccessibilityElement = false
        accessibilityElements = [maleButton, femaleButton]
    }
    
    private func setupConstraints() {
        maleButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.trailing.equalTo(femaleButton.snp.leading)
            make.width.equalTo(femaleButton)
        }

        femaleButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.width.equalTo(maleButton)
        }
    }
    
    // MARK: - Actions
    @objc private func genderButtonTapped(_ sender: UIButton) {
        selectedGender = sender.tag == 0 ? "male" : "female"
    }
    
    private func updateButtonAppearance() {
        func applyBase(_ b: UIButton) {
            b.backgroundColor = .clear
            b.setTitleColor(gray, for: .normal)
            b.layer.borderColor = gray?.cgColor
        }
        applyBase(maleButton)
        applyBase(femaleButton)
        

        if selectedGender == "male" {
            maleButton.backgroundColor = accent
        } else if selectedGender == "female" {
            femaleButton.backgroundColor = accent
        }
    }
}
