//
//  SafariView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI
import SafariServices

/// UIViewControllerRepresentable wrapper for SFSafariViewController.
struct SafariView: UIViewControllerRepresentable {

    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        let vc = SFSafariViewController(url: url, configuration: config)
        vc.preferredControlTintColor = UIColor(Color.accentOrange)
        return vc
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
