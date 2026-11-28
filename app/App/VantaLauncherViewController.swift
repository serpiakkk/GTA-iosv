import UIKit

/// VANTA is the branded launcher shell. The game engine remains isolated in
/// NativePortViewController and is only created after the player presses Launch.
final class VantaLauncherViewController: UIViewController {
    private let settings = GameSettings.shared
    private let accent = UIColor(red: 0.96, green: 0.48, blue: 0.16, alpha: 1)
    private let background = UIColor(red: 0.035, green: 0.047, blue: 0.063, alpha: 1)
    private let panel = UIColor(red: 0.075, green: 0.09, blue: 0.11, alpha: 1)
    private let muted = UIColor(red: 0.57, green: 0.62, blue: 0.67, alpha: 1)
    private let gradient = CAGradientLayer()
    private let launchAction = UIButton(type: .system)
    private let modeButtons = [GameMode.story: UIButton(type: .system), GameMode.sandbox: UIButton(type: .system)]

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = background
        gradient.colors = [
            UIColor(red: 0.075, green: 0.09, blue: 0.11, alpha: 1).cgColor,
            background.cgColor,
            UIColor(red: 0.055, green: 0.065, blue: 0.08, alpha: 1).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(gradient, at: 0)
        buildInterface()
        refresh()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradient.frame = view.bounds
    }

    private func buildInterface() {
        let rail = UIStackView()
        rail.axis = .vertical
        rail.alignment = .center
        rail.spacing = 18
        rail.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rail)

        let mark = UILabel()
        mark.text = "V"
        mark.font = .systemFont(ofSize: 28, weight: .black)
        mark.textColor = accent
        mark.textAlignment = .center
        mark.backgroundColor = panel
        mark.layer.cornerRadius = 15
        mark.layer.borderWidth = 1
        mark.layer.borderColor = accent.withAlphaComponent(0.45).cgColor
        mark.clipsToBounds = true
        mark.translatesAutoresizingMaskIntoConstraints = false
        rail.addArrangedSubview(mark)
        NSLayoutConstraint.activate([mark.widthAnchor.constraint(equalToConstant: 46), mark.heightAnchor.constraint(equalToConstant: 46)])

        rail.addArrangedSubview(navIcon("house.fill", selected: true) {})
        rail.addArrangedSubview(navIcon("slider.horizontal.3", selected: false) { [weak self] in self?.openSettings() })
        rail.addArrangedSubview(navIcon("externaldrive.fill", selected: false) { [weak self] in self?.openSettings() })
        let spacer = UIView()
        rail.addArrangedSubview(spacer)
        rail.addArrangedSubview(navIcon("gearshape.fill", selected: false) { [weak self] in self?.openSettings() })
        NSLayoutConstraint.activate([
            rail.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            rail.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            rail.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14),
            rail.widthAnchor.constraint(equalToConstant: 54)
        ])

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 12
        content.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(content)
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: rail.trailingAnchor, constant: 18),
            content.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -18),
            content.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            content.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14)
        ])

        let top = UIStackView()
        top.axis = .horizontal
        top.alignment = .center
        top.spacing = 10
        let brand = UILabel()
        brand.text = "VANTA"
        brand.font = .systemFont(ofSize: 19, weight: .black)
        brand.textColor = .white
        let slash = UILabel()
        slash.text = "/  MOBILE GAME HUB"
        slash.font = .systemFont(ofSize: 10, weight: .bold)
        slash.textColor = muted
        let topSpacer = UIView()
        top.addArrangedSubview(brand)
        top.addArrangedSubview(slash)
        top.addArrangedSubview(topSpacer)
        content.addArrangedSubview(top)
        top.heightAnchor.constraint(equalToConstant: 34).isActive = true

        let body = UIStackView()
        body.axis = .vertical
        body.spacing = 12
        body.alignment = .fill
        content.addArrangedSubview(body)

        let left = UIStackView()
        left.axis = .vertical
        left.spacing = 10
        body.addArrangedSubview(left)

        let hero = UIView()
        hero.backgroundColor = UIColor(red: 0.105, green: 0.12, blue: 0.14, alpha: 1)
        styleCard(hero, radius: 20, border: UIColor.white.withAlphaComponent(0.08))
        left.addArrangedSubview(hero)
        hero.heightAnchor.constraint(equalToConstant: 205).isActive = true

        let eyebrow = UILabel()
        eyebrow.text = "YOUR WORLD. YOUR RULES."
        eyebrow.font = .systemFont(ofSize: 9, weight: .heavy)
        eyebrow.textColor = accent
        let title = UILabel()
        title.text = "VANTA"
        title.font = .systemFont(ofSize: 38, weight: .black)
        title.textColor = .white
        let subtitle = UILabel()
        subtitle.text = "A custom native iOS experience"
        subtitle.font = .systemFont(ofSize: 12, weight: .medium)
        subtitle.textColor = muted
        let copy = UIStackView(arrangedSubviews: [eyebrow, title, subtitle])
        copy.axis = .vertical
        copy.spacing = 2
        copy.translatesAutoresizingMaskIntoConstraints = false
        hero.addSubview(copy)

        let watermark = UILabel()
        watermark.text = "V"
        watermark.font = .systemFont(ofSize: 176, weight: .black)
        watermark.textColor = accent.withAlphaComponent(0.10)
        watermark.translatesAutoresizingMaskIntoConstraints = false
        hero.addSubview(watermark)

        var playConfig = UIButton.Configuration.filled()
        playConfig.title = "LAUNCH EXPERIENCE"
        playConfig.image = UIImage(systemName: "play.fill")
        playConfig.imagePadding = 9
        playConfig.baseBackgroundColor = accent
        playConfig.baseForegroundColor = UIColor(red: 0.08, green: 0.07, blue: 0.06, alpha: 1)
        playConfig.cornerStyle = .large
        playConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 17, bottom: 10, trailing: 17)
        launchAction.configuration = playConfig
        launchAction.titleLabel?.font = .systemFont(ofSize: 11, weight: .black)
        launchAction.addAction(UIAction { [weak self] _ in self?.launchGame() }, for: .touchUpInside)
        launchAction.translatesAutoresizingMaskIntoConstraints = false
        hero.addSubview(launchAction)

        NSLayoutConstraint.activate([
            copy.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 20),
            copy.topAnchor.constraint(equalTo: hero.topAnchor, constant: 14),
            watermark.trailingAnchor.constraint(equalTo: hero.trailingAnchor, constant: -22),
            watermark.centerYAnchor.constraint(equalTo: hero.centerYAnchor, constant: 8),
            launchAction.leadingAnchor.constraint(equalTo: hero.leadingAnchor, constant: 20),
            launchAction.bottomAnchor.constraint(equalTo: hero.bottomAnchor, constant: -13),
            launchAction.heightAnchor.constraint(equalToConstant: 38)
        ])

        let modesTitle = sectionTitle("SELECT GAME MODE", trailing: "APPLIES ON NEXT LAUNCH")
        left.addArrangedSubview(modesTitle)
        let modes = UIStackView()
        modes.axis = .horizontal
        modes.spacing = 10
        modes.distribution = .fillEqually
        for mode in GameMode.allCases {
            let button = modeButtons[mode]!
            button.contentHorizontalAlignment = .leading
            button.titleLabel?.numberOfLines = 1
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                self.settings.gameMode = mode
                self.refresh()
            }, for: .touchUpInside)
            modes.addArrangedSubview(button)
        }
        left.addArrangedSubview(modes)
        modes.heightAnchor.constraint(equalToConstant: 82).isActive = true

        let footer = UIStackView()
        footer.axis = .horizontal
        footer.spacing = 8
        let controller = UILabel()
        controller.text = "●  TOUCH + CONTROLLER SUPPORT"
        controller.font = .monospacedSystemFont(ofSize: 9, weight: .medium)
        controller.textColor = muted
        let footerSpace = UIView()
        let version = UILabel()
        version.text = "VANTA BUILD 01"
        version.font = .monospacedSystemFont(ofSize: 9, weight: .medium)
        version.textColor = muted
        footer.addArrangedSubview(controller)
        footer.addArrangedSubview(footerSpace)
        footer.addArrangedSubview(version)
        left.addArrangedSubview(footer)

        NSLayoutConstraint.activate([
            body.heightAnchor.constraint(equalTo: content.heightAnchor, constant: -46)
        ])
    }

    private func navIcon(_ symbol: String, selected: Bool, action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: symbol), for: .normal)
        b.tintColor = selected ? accent : muted
        b.backgroundColor = selected ? accent.withAlphaComponent(0.13) : .clear
        b.layer.cornerRadius = 13
        b.addAction(UIAction { _ in action() }, for: .touchUpInside)
        b.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([b.widthAnchor.constraint(equalToConstant: 44), b.heightAnchor.constraint(equalToConstant: 44)])
        return b
    }

    private func sectionTitle(_ title: String, trailing: String? = nil) -> UIStackView {
        let left = UILabel()
        left.text = title
        left.font = .systemFont(ofSize: 9, weight: .heavy)
        left.textColor = muted
        let row = UIStackView(arrangedSubviews: [left])
        row.axis = .horizontal
        row.alignment = .center
        if let trailing {
            let right = UILabel()
            right.text = trailing
            right.font = .systemFont(ofSize: 8, weight: .medium)
            right.textColor = muted.withAlphaComponent(0.75)
            row.addArrangedSubview(UIView())
            row.addArrangedSubview(right)
        }
        return row
    }

    private func styleCard(_ view: UIView, radius: CGFloat, border: UIColor) {
        view.layer.cornerRadius = radius
        view.layer.borderWidth = 1
        view.layer.borderColor = border.cgColor
        view.clipsToBounds = true
    }

    private func styleOutlineButton(_ button: UIButton) {
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 9, weight: .bold)
        button.backgroundColor = panel
        button.layer.cornerRadius = 10
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.09).cgColor
    }

    private func refresh() {
        let mode = settings.gameMode
        for (candidate, button) in modeButtons {
            var c = UIButton.Configuration.filled()
            c.title = candidate == .story ? "STORY MODE" : "SANDBOX"
            c.subtitle = candidate == .story ? "Campaign and saved progress" : "Free roam"
            c.image = UIImage(systemName: candidate == .story ? "book.closed.fill" : "map.fill")
            c.imagePadding = 8
            c.cornerStyle = .large
            c.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 14)
            c.baseBackgroundColor = candidate == mode ? accent.withAlphaComponent(0.20) : panel
            c.baseForegroundColor = candidate == mode ? .white : muted
            button.configuration = c
            button.layer.cornerRadius = 12
            button.layer.borderWidth = 1
            button.layer.borderColor = (candidate == mode ? accent.withAlphaComponent(0.75) : UIColor.white.withAlphaComponent(0.07)).cgColor
        }
    }

    private func validServer(_ value: String) -> Bool {
        guard let url = URL(string: value), let scheme = url.scheme?.lowercased(), ["https", "http"].contains(scheme), url.host != nil else { return false }
        return true
    }

    private func configureServer() {
        let alert = UIAlertController(title: "Game file server", message: "Enter the HTTPS address of your own server containing the game files.", preferredStyle: .alert)
        alert.addTextField { field in
            field.placeholder = "https://your-device.tailnet.ts.net"
            field.keyboardType = .URL
            field.autocapitalizationType = .none
            field.autocorrectionType = .no
            field.text = self.settings.assetServer
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard let self, let value = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines), self.validServer(value) else {
                self?.showMessage("Invalid server address", "Use a complete http:// or https:// address.")
                return
            }
            let normalized = value.hasSuffix("/") ? String(value.dropLast()) : value
            self.settings.assetServer = normalized
            self.refresh()
            self.checkServer(normalized)
        })
        present(alert, animated: true)
    }

    private func checkServer(_ address: String) {
        guard let url = URL(string: address + "/data/manifest.json") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 8
        URLSession.shared.dataTask(with: request) { [weak self] _, response, error in
            DispatchQueue.main.async {
                guard let self else { return }
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                if error == nil && code == 200 {
                    self.showMessage("Server reachable", "VANTA can reach the game file manifest.")
                } else {
                    self.showMessage("Server saved", "The address is saved, but the manifest check did not return HTTP 200. Check that the server is running and supports /data/manifest.json.")
                }
            }
        }.resume()
    }

    private func openSettings() {
        let controller = SettingsViewController(engineRunning: false)
        let navigation = UINavigationController(rootViewController: controller)
        navigation.modalPresentationStyle = .formSheet
        navigation.overrideUserInterfaceStyle = .dark
        present(navigation, animated: true)
    }

    private func launchGame() {
        guard validServer(settings.assetServer) else {
            configureServer()
            return
        }
        if settings.gameModeChoice == nil { settings.gameModeChoice = settings.gameMode }
        let game = NativePortViewController()
        game.launchImmediately = true
        game.modalPresentationStyle = .fullScreen
        present(game, animated: true)
    }

    private func showMessage(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
