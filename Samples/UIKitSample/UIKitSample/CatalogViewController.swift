import SheetFlow
import UIKit

/// Root catalog listing UIKit SheetFlow demos.
final class CatalogViewController: UITableViewController {
    private enum Sample: Int, CaseIterable {
        case basic
        case detents
        case floating
        case nested
        case queue
        case customHost

        var title: String {
            switch self {
            case .basic: return "Basic Sheet"
            case .detents: return "Multiple Detents"
            case .floating: return "Floating Sheet"
            case .nested: return "Nested from UIKit"
            case .queue: return "Priority Alert Sheet"
            case .customHost: return "SheetFlowViewController"
            }
        }

        var subtitle: String {
            switch self {
            case .basic: return "presentSheetFlow convenience API"
            case .detents: return "medium + large snap points"
            case .floating: return "Inset floating style"
            case .nested: return "Present another sheet from content"
            case .queue: return "Critical priority override"
            case .customHost: return "Full UIKit host controller"
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "SheetFlow UIKit"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        navigationController?.navigationBar.prefersLargeTitles = true

        let version = UIBarButtonItem(
            title: "v\(SheetFlow.version)",
            style: .plain,
            target: nil,
            action: nil
        )
        version.isEnabled = false
        navigationItem.rightBarButtonItem = version
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Sample.allCases.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let sample = Sample(rawValue: indexPath.row)!
        var config = cell.defaultContentConfiguration()
        config.text = sample.title
        config.secondaryText = sample.subtitle
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let sample = Sample(rawValue: indexPath.row) else { return }

        switch sample {
        case .basic:
            presentBasic()
        case .detents:
            presentDetents()
        case .floating:
            presentFloating()
        case .nested:
            presentNested()
        case .queue:
            presentPriorityAlert()
        case .customHost:
            presentCustomHost()
        }
    }
}
