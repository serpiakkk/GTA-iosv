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
    private let connectionLabel = UILabel()
    private let deviceLabel = UILabel()
    private let presetLabel = UILabel()
    private let serverAction = UIButton(type: .system)
    private let launchAction = UIButton(type: .system)
    private let modeButtons = [GameMode.story: UIButton(type: .system), GameMode.sandbox: UIButton(type: .system)]
    private let fps30 = UIButton(type: .system)
    private let fps60 = UIButton(type: .system)
    private let graphicsAction = UIButton(type: .system)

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
        let live = UILabel()
        live.text = "●  NATIVE ENGINE"
        live.font = .monospacedSystemFont(ofSize: 10, weight: .bold)
        live.textColor = UIColor(red: 0.45, green: 0.82, blue: 0.62, alpha: 1)
        let settings = smallButton("SETTINGS", symbol: "slider.horizontal.3") { [weak self] in self?.openSettings() }
        top.addArrangedSubview(brand)
        top.addArrangedSubview(slash)
        top.addArrangedSubview(topSpacer)
        top.addArrangedSubview(live)
        top.addArrangedSubview(settings)
        content.addArrangedSubview(top)
        top.heightAnchor.constraint(equalToConstant: 34).isActive = true

        let body = UIStackView()
        body.axis = .horizontal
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
        hero.heightAnchor.constraint(equalToConstant: 130).isActive = true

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
        modes.heightAnchor.constraint(equalToConstant: 56).isActive = true

        let actions = UIStackView()
        actions.axis = .horizontal
        actions.spacing = 8
        actions.distribution = .fillEqually
        serverAction.setTitle("  GAME FILE SERVER", for: .normal)
        serverAction.setImage(UIImage(systemName: "server.rack"), for: .normal)
        styleOutlineButton(serverAction)
        serverAction.addAction(UIAction { [weak self] _ in self?.configureServer() }, for: .touchUpInside)
        let files = smallButton("GAME FILES", symbol: "folder") { [weak self] in self?.openSettings() }
        let tune = smallButton("AUTO TUNE", symbol: "gauge.with.dots.needle.67percent") { [weak self] in self?.autoTune() }
        actions.addArrangedSubview(serverAction)
        actions.addArrangedSubview(files)
        actions.addArrangedSubview(tune)
        left.addArrangedSubview(actions)
        actions.heightAnchor.constraint(equalToConstant: 34).isActive = true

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

        let right = UIStackView()
        right.axis = .vertical
        right.spacing = 10
        body.addArrangedSubview(right)
        right.widthAnchor.constraint(equalToConstant: 218).isActive = true

        let status = UIView()
        status.backgroundColor = panel
        styleCard(status, radius: 17, border: UIColor.white.withAlphaComponent(0.07))
        right.addArrangedSubview(status)
        status.heightAnchor.constraint(equalToConstant: 108).isActive = true
        let statusTitle = sectionTitle("SYSTEM STATUS")
        let dot = UILabel()
        dot.text = "●"
        dot.textColor = UIColor(red: 0.45, green: 0.82, blue: 0.62, alpha: 1)
        let statusRow = UIStackView(arrangedSubviews: [statusTitle, UIView(), dot])
        statusRow.translatesAutoresizingMaskIntoConstraints = false
        status.addSubview(statusRow)
        connectionLabel.font = .systemFont(ofSize: 12, weight: .bold)
        connectionLabel.textColor = .white
        connectionLabel.numberOfLines = 1
        deviceLabel.font = .systemFont(ofSize: 9, weight: .medium)
        deviceLabel.textColor = muted
        deviceLabel.numberOfLines = 2
        presetLabel.font = .systemFont(ofSize: 10, weight: .semibold)
        presetLabel.textColor = accent
        let statusStack = UIStackView(arrangedSubviews: [connectionLabel, deviceLabel, presetLabel])
        statusStack.axis = .vertical
        statusStack.spacing = 5
        statusStack.translatesAutoresizingMaskIntoConstraints = false
        status.addSubview(statusStack)
        NSLayoutConstraint.activate([
            statusRow.leadingAnchor.constraint(equalTo: status.leadingAnchor, constant: 14),
            statusRow.trailingAnchor.constraint(equalTo: status.trailingAnchor, constant: -14),
            statusRow.topAnchor.constraint(equalTo: status.topAnchor, constant: 13),
            statusStack.leadingAnchor.constraint(equalTo: status.leadingAnchor, constant: 14),
            statusStack.trailingAnchor.constraint(equalTo: status.trailingAnchor, constant: -14),
            statusStack.topAnchor.constraint(equalTo: statusRow.bottomAnchor, constant: 12)
        ])

        let performance = UIView()
        performance.backgroundColor = panel
        styleCard(performance, radius: 17, border: UIColor.white.withAlphaComponent(0.07))
        right.addArrangedSubview(performance)
        performance.heightAnchor.constraint(equalToConstant: 130).isActive = true
        let perfTitle = sectionTitle("PERFORMANCE")
        perfTitle.translatesAutoresizingMaskIntoConstraints = false
        performance.addSubview(perfTitle)
        let fpsCaption = UILabel()
        fpsCaption.text = "FRAME RATE LIMIT"
        fpsCaption.font = .systemFont(ofSize: 9, weight: .bold)
        fpsCaption.textColor = muted
        let fpsRow = UIStackView(arrangedSubviews: [fpsCaption, UIView(), fps30, fps60])
        fpsRow.axis = .horizontal
        fpsRow.alignment = .center
        fpsRow.spacing = 5
        fpsRow.translatesAutoresizingMaskIntoConstraints = false
        performance.addSubview(fpsRow)
        let graphicsCaption = UILabel()
        graphicsCaption.text = "GRAPHICS PRESET"
        graphicsCaption.font = .systemFont(ofSize: 9, weight: .bold)
        graphicsCaption.textColor = muted
        graphicsCaption.translatesAutoresizingMaskIntoConstraints = false
        performance.addSubview(graphicsCaption)
        var graphicsConfig = UIButton.Configuration.gray()
        graphicsConfig.cornerStyle = .medium
        graphicsConfig.contentInsets = NSDirectionalEdgeInsets(top: 7, leading: 9, bottom: 7, trailing: 9)
        graphicsAction.configuration = graphicsConfig
        graphicsAction.contentHorizontalAlignment = .leading
        graphicsAction.titleLabel?.font = .systemFont(ofSize: 10, weight: .bold)
        graphicsAction.translatesAutoresizingMaskIntoConstraints = false
        performance.addSubview(graphicsAction)
        NSLayoutConstraint.activate([
            perfTitle.leadingAnchor.constraint(equalTo: performance.leadingAnchor, constant: 14),
            perfTitle.topAnchor.constraint(equalTo: performance.topAnchor, constant: 12),
            fpsRow.leadingAnchor.constraint(equalTo: performance.leadingAnchor, constant: 14),
            fpsRow.trailingAnchor.constraint(equalTo: performance.trailingAnchor, constant: -14),
            fpsRow.topAnchor.constraint(equalTo: perfTitle.bottomAnchor, constant: 10),
            fps30.widthAnchor.constraint(equalToConstant: 42),
            fps60.widthAnchor.constraint(equalToConstant: 42),
            graphicsCaption.leadingAnchor.constraint(equalTo: performance.leadingAnchor, constant: 14),
            graphicsCaption.topAnchor.constraint(equalTo: fpsRow.bottomAnchor, constant: 10),
            graphicsAction.leadingAnchor.constraint(equalTo: performance.leadingAnchor, constant: 14),
            graphicsAction.trailingAnchor.constraint(equalTo: performance.trailingAnchor, constant: -14),
            graphicsAction.topAnchor.constraint(equalTo: graphicsCaption.bottomAnchor, constant: 4),
            graphicsAction.heightAnchor.constraint(equalToConstant: 30)
        ])

        fps30.addAction(UIAction { [weak self] _ in self?.setFPS(false) }, for: .touchUpInside)
        fps60.addAction(UIAction { [weak self] _ in self?.setFPS(true) }, for: .touchUpInside)
        configureFPSButton(fps30, title: "30")
        configureFPSButton(fps60, title: "60")

        let notice = UILabel()
        notice.text = "Performance varies by device, memory and thermal conditions."
        notice.font = .systemFont(ofSize: 9, weight: .regular)
        notice.textColor = muted
        notice.numberOfLines = 2
        right.addArrangedSubview(notice)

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

    private func smallButton(_ title: String, symbol: String, action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle("  " + title, for: .normal)
        b.setImage(UIImage(systemName: symbol), for: .normal)
        b.tintColor = .white
        b.titleLabel?.font = .systemFont(ofSize: 9, weight: .bold)
        b.backgroundColor = panel
        b.layer.cornerRadius = 10
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor
        b.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return b
    }

    private func configureFPSButton(_ button: UIButton, title: String) {
        var c = UIButton.Configuration.filled()
        c.title = title
        c.cornerStyle = .medium
        c.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 8, bottom: 5, trailing: 8)
        button.configuration = c
        button.titleLabel?.font = .systemFont(ofSize: 10, weight: .bold)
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
            c.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 10)
            c.baseBackgroundColor = candidate == mode ? accent.withAlphaComponent(0.20) : panel
            c.baseForegroundColor = candidate == mode ? .white : muted
            button.configuration = c
            button.layer.cornerRadius = 12
            button.layer.borderWidth = 1
            button.layer.borderColor = (candidate == mode ? accent.withAlphaComponent(0.75) : UIColor.white.withAlphaComponent(0.07)).cgColor
        }

        let serverReady = validServer(settings.assetServer)
        connectionLabel.text = serverReady ? "FILE SERVER CONFIGURED" : "FILE SERVER REQUIRED"
        connectionLabel.textColor = serverReady ? UIColor(red: 0.45, green: 0.82, blue: 0.62, alpha: 1) : UIColor(red: 1, green: 0.63, blue: 0.35, alpha: 1)
        serverAction.setTitle(serverReady ? "  SERVER CONFIGURED" : "  CONFIGURE SERVER", for: .normal)
        deviceLabel.text = settings.tier.summary
        presetLabel.text = "RECOMMENDED  ·  " + settings.tier.recommended.title.uppercased()
        launchAction.isEnabled = serverReady
        launchAction.alpha = serverReady ? 1 : 0.55

        var config = graphicsAction.configuration ?? .gray()
        config.title = settings.graphicsPreset.title + "  ·  " + String(settings.graphicsPreset.height) + "p"
        graphicsAction.configuration = config
        let menu = UIMenu(children: settings.tier.allowed.map { preset in
            UIAction(title: preset.title + " · " + String(preset.height) + "p", state: preset == settings.graphicsPreset ? .on : .off) { [weak self] _ in
                self?.settings.graphicsPreset = preset
                self?.refresh()
            }
        })
        graphicsAction.menu = menu
        graphicsAction.showsMenuAsPrimaryAction = true
        let fpsOn = settings.sixtyFPS
        styleFPS(fps30, selected: !fpsOn)
        styleFPS(fps60, selected: fpsOn)
    }

    private func styleFPS(_ button: UIButton, selected: Bool) {
        var c = button.configuration ?? .filled()
        c.baseBackgroundColor = selected ? accent : UIColor.white.withAlphaComponent(0.07)
        c.baseForegroundColor = selected ? UIColor.black : UIColor.white
        button.configuration = c
    }

    private func setFPS(_ enabled: Bool) {
        settings.sixtyFPS = enabled
        refresh()
    }

    private func autoTune() {
        settings.graphicsPreset = settings.tier.recommended
        settings.sixtyFPS = false
        settings.resolutionScale = 0.85
        refresh()
        let alert = UIAlertController(title: "VANTA optimized", message: "Applied the device-recommended graphics preset, 30 FPS limit and 85% render scale. Actual performance depends on device temperature and available memory.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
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
