//
//  ModulesViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class ModulesViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var tableView: UITableView!

    private var modules: [CampusModule] {
        return AppStateManager.shared.modules
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Campus Modules"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 88
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let bg = CampusTheme.current.canvasBackgroundColor
        view.backgroundColor = bg
        tableView.backgroundColor = bg
        tableView.reloadData()
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return modules.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ModuleCell", for: indexPath) as? ModuleTableViewCell else {
            return UITableViewCell()
        }
        let module = modules[indexPath.row]
        let isCompleted = AppStateManager.shared.isModuleCompleted(module.id)
        cell.configure(with: module, isCompleted: isCompleted)
        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let selectedModule = modules[indexPath.row]
        performSegue(withIdentifier: "ShowModuleDetail", sender: selectedModule)
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ShowModuleDetail",
           let detailVC = segue.destination as? ModuleDetailViewController,
           let selectedModule = sender as? CampusModule {
            detailVC.module = selectedModule
        }
    }
}
