//
//  DashboardViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit
import MapKit

class DashboardViewController: UIViewController, MKMapViewDelegate {

    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var rankLabel: UILabel!
    @IBOutlet weak var xpLabel: UILabel!
    @IBOutlet weak var xpProgressView: UIProgressView!
    @IBOutlet weak var completedCountLabel: UILabel!
    @IBOutlet weak var badgesCountLabel: UILabel!
    @IBOutlet weak var campusMapView: MKMapView!

    private let viewModel = DashboardViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Dashboard"
        configureStyling()
        campusMapView.delegate = self
        campusMapView.setRegion(viewModel.defaultMapRegion, animated: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyTheme()
        refreshDashboard()
    }

    private func applyTheme() {
        let theme = CampusTheme.current
        view.backgroundColor = theme.canvasBackgroundColor
        rankLabel.textColor = theme.primaryColor
        xpProgressView.progressTintColor = theme.primaryColor
        xpProgressView.trackTintColor = theme.primaryColor.withAlphaComponent(0.15)

        if let modCard = completedCountLabel.superview?.superview {
            modCard.layer.borderColor = theme.primaryColor.withAlphaComponent(0.25).cgColor
            modCard.backgroundColor = theme.primaryColor.withAlphaComponent(0.12)
            completedCountLabel.textColor = theme.primaryColor
        }
        if let badgeCard = badgesCountLabel.superview?.superview {
            badgeCard.layer.borderColor = theme.secondaryColor.withAlphaComponent(0.25).cgColor
            badgeCard.backgroundColor = theme.secondaryColor.withAlphaComponent(0.12)
            badgesCountLabel.textColor = theme.secondaryColor
        }
    }

    private func configureStyling() {
        xpProgressView.progressTintColor = .systemIndigo
        xpProgressView.trackTintColor = UIColor.systemIndigo.withAlphaComponent(0.15)
        xpProgressView.layer.cornerRadius = 4
        xpProgressView.clipsToBounds = true

        campusMapView.layer.cornerRadius = 14
        campusMapView.layer.borderWidth = 1
        campusMapView.layer.borderColor = UIColor.separator.cgColor

        if let modCard = completedCountLabel.superview?.superview {
            modCard.layer.cornerRadius = 16
            modCard.layer.borderWidth = 1
            modCard.layer.borderColor = UIColor.systemIndigo.withAlphaComponent(0.25).cgColor
            modCard.backgroundColor = UIColor.systemIndigo.withAlphaComponent(0.12)
            completedCountLabel.textColor = .systemIndigo
        }
        if let badgeCard = badgesCountLabel.superview?.superview {
            badgeCard.layer.cornerRadius = 16
            badgeCard.layer.borderWidth = 1
            badgeCard.layer.borderColor = UIColor.systemOrange.withAlphaComponent(0.25).cgColor
            badgeCard.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.12)
            badgesCountLabel.textColor = .systemOrange
        }
    }

    private func refreshDashboard() {
        welcomeLabel.text = viewModel.welcomeText
        rankLabel.text = viewModel.rankText
        xpLabel.text = viewModel.xpText
        xpProgressView.setProgress(viewModel.xpProgress, animated: true)
        completedCountLabel.text = viewModel.completedModulesText
        badgesCountLabel.text = viewModel.badgesCountText

        xpProgressView.accessibilityLabel = "XP Progress"
        campusMapView.accessibilityLabel = "Campus Exploration Map"

        campusMapView.removeAnnotations(campusMapView.annotations)
        campusMapView.addAnnotations(viewModel.mapAnnotations)
    }

    // MARK: - MKMapViewDelegate

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard let zoneAnnotation = annotation as? CampusZoneAnnotation else { return nil }

        let identifier = "CampusZonePin"
        let annotationView = (mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView)
            ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)

        annotationView.annotation = annotation
        annotationView.canShowCallout = true

        if zoneAnnotation.isUnlocked {
            annotationView.markerTintColor = .systemGreen
            annotationView.glyphImage = UIImage(systemName: "checkmark.seal.fill")
        } else {
            annotationView.markerTintColor = CampusTheme.current.primaryColor
            annotationView.glyphImage = UIImage(systemName: "lock.fill")
        }

        return annotationView
    }
}
