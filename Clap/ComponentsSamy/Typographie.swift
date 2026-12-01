//
//  Typographie.swift
//  Clap
//
//  Created by Apprenant 100 on 01/12/2026.
//

import SwiftUI

extension Font {
    static let corps = Font.custom("Inter18pt-Regular", size: 17)
    static let corpsFort = Font.custom("Inter18pt-Bold", size: 17)
    static let legende = Font.custom("Inter18pt-Regular", size: 13)
    static let etiquette = Font.custom("Inter18pt-Bold", size: 12)
}

extension CGFloat {
    // Corner radius
    static let rayonS: CGFloat = 8
    static let rayonM: CGFloat = 14
    static let rayonL: CGFloat = 22
    static let rayonPilule: CGFloat = 999

    // Spacing
    static let espace1: CGFloat = 4
    static let espace2: CGFloat = 8
    static let espace4: CGFloat = 16
    static let espace6: CGFloat = 24
    static let espace8: CGFloat = 32
}
