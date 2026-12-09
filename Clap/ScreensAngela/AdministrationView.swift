//
//  AdministrationView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import SwiftUI
import SwiftData

struct AdministrationView: View {

    @Environment(SessionViewModel.self) private var session
    @Environment(\.modelContext) private var modelContext

    @State private var viewModel = AdministrationViewModel()

    // MARK: - Interface principale

    var body: some View {

        ZStack {

            Color.fondEcran.ignoresSafeArea()

            if let administrateur = session.profilConnected,
               AdministrateurService.estAdministrateur(
                   profil: administrateur
               ) {

                contenuAdministration(
                    administrateur: administrateur
                )

            } else {

                ContentUnavailableView(
                    "Accès interdit",
                    systemImage: "lock.shield",
                    description: Text(
                        "Cet espace est réservé aux administrateurs CLAP."
                    )
                )
                .foregroundStyle(.white)
            }
        }
        .navigationTitle("Administration CLAP")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {

            if let administrateur = session.profilConnected {

                viewModel.chargerHabilitations(
                    administrateur: administrateur
                )
//#if DEBUG
//
//if AdministrateurService.estAdministrateur(
//    profil: administrateur
//) {
//
//    do {
//
//        let profilRepository = ProfilRepository(
//            modelContext: modelContext
//        )
//
//        let habilitationRepository = try HabilitationContainer.shared
//            .creerRepository()
//
//        try MaintenanceHabilitationService.auditer(
//            profilRepository: profilRepository,
//            habilitationRepository: habilitationRepository
//        )
//        try MaintenanceHabilitationService.reparerProfils(
//            profilRepository: profilRepository,
//            habilitationRepository: habilitationRepository,
//            simulation: true
//        )
//        
//        // Vérification après réparation
//
//        try MaintenanceHabilitationService.auditer(
//            profilRepository: profilRepository,
//            habilitationRepository: habilitationRepository
//        )
//    } catch {
//
//        print("Erreur audit RBAC : \(error)")
//    }
//}
//
//#endif
            }
        }
    }

    // MARK: - Contenu administratif

    private func contenuAdministration(
        administrateur: Profil
    ) -> some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                tableauDeBord

                if !viewModel.messageErreur.isEmpty {

                    Text(viewModel.messageErreur)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                sectionHabilitations(
                    titre: "DEMANDES EN ATTENTE",
                    habilitations: viewModel.demandesEnAttente,
                    administrateur: administrateur
                )

                sectionHabilitations(
                    titre: "HABILITATIONS VALIDÉES",
                    habilitations: viewModel.habilitationsValidees,
                    administrateur: administrateur
                )

                sectionHabilitations(
                    titre: "HABILITATIONS INACTIVES",
                    habilitations: viewModel.habilitationsInactives,
                    administrateur: administrateur
                )
            }
            .padding()
        }
        .foregroundStyle(.white)
    }

    // MARK: - Tableau de bord

    private var tableauDeBord: some View {

        HStack(spacing: 10) {

            indicateur(
                titre: "En attente",
                nombre: viewModel.demandesEnAttente.count,
                couleur: .orange
            )

            indicateur(
                titre: "Validées",
                nombre: viewModel.habilitationsValidees.count,
                couleur: .green
            )

            indicateur(
                titre: "Inactives",
                nombre: viewModel.habilitationsInactives.count,
                couleur: .red
            )
        }
    }

    private func indicateur(
        titre: String,
        nombre: Int,
        couleur: Color
    ) -> some View {

        VStack(spacing: 8) {

            Text("\(nombre)")
                .font(.title.bold())
                .foregroundStyle(couleur)

            Text(titre)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Sections des habilitations

    private func sectionHabilitations(
        titre: String,
        habilitations: [HabilitationProfessionnelle],
        administrateur: Profil
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text(titre)
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.7))

            if habilitations.isEmpty {

                Text("Aucune habilitation")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))

            } else {

                ForEach(habilitations) { habilitation in

                    carteHabilitation(
                        habilitation: habilitation,
                        administrateur: administrateur
                    )
                }
            }
        }
    }

    // MARK: - Carte d'habilitation

    private func carteHabilitation(
        habilitation: HabilitationProfessionnelle,
        administrateur: Profil
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Text(habilitation.emailProfil)
                .font(.corpsFort)

            Text(habilitation.roleDemande.rawValue)
                .font(.subheadline)

            Text(habilitation.statut.rawValue)
                .foregroundStyle(
                    couleurStatut(habilitation.statut)
                )

            Text(
                "Demande du \(habilitation.dateDemande.formatted(date: .numeric, time: .omitted))"
            )
            .font(.caption)

            if let dateDecision = habilitation.dateDecision {

                Text(
                    "Décision du \(dateDecision.formatted(date: .numeric, time: .omitted))"
                )
                .font(.caption)
            }

            if let decideur = habilitation.administrateurDecision {

                Text("Décision par : \(decideur)")
                    .font(.caption)
            }

            boutonsDecision(
                habilitation: habilitation,
                administrateur: administrateur
            )
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Actions administratives

    @ViewBuilder
    private func boutonsDecision(
        habilitation: HabilitationProfessionnelle,
        administrateur: Profil
    ) -> some View {

        switch habilitation.statut {

        case .enAttente:

            HStack(spacing: 12) {

                boutonDecision(
                    titre: "Valider",
                    decision: .validee,
                    habilitation: habilitation,
                    administrateur: administrateur
                )

                boutonDecision(
                    titre: "Refuser",
                    decision: .refusee,
                    habilitation: habilitation,
                    administrateur: administrateur
                )
            }

        case .validee:

            boutonDecision(
                titre: "Révoquer",
                decision: .revoquee,
                habilitation: habilitation,
                administrateur: administrateur
            )

        case .refusee, .revoquee, .annulee:

            EmptyView()
        }
    }

    private func boutonDecision(
        titre: String,
        decision: StatutHabilitation,
        habilitation: HabilitationProfessionnelle,
        administrateur: Profil
    ) -> some View {

        Button {

            viewModel.traiterHabilitation(
                habilitation: habilitation,
                decision: decision,
                administrateur: administrateur,
                profilRepository: ProfilRepository(modelContext: modelContext)
            )

        } label: {

            Text(titre)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(CinemaButtonStyle())
    }

    // MARK: - Couleurs des statuts

    private func couleurStatut(
        _ statut: StatutHabilitation
    ) -> Color {

        switch statut {

        case .enAttente:
            return .orange

        case .validee:
            return .green

        case .refusee, .revoquee, .annulee:
            return .red
        }
    }
}

#Preview {

    let administrateur = Profil(
        nom: "Administration",
        prenom: "CLAP",
        email: "administrateur@clap.fr",
        role: .utilisateur,
        ville: "Nîmes"
    )

    NavigationStack {

        AdministrationView()
    }
    .environment(
        SessionViewModel(
            profilConnected: administrateur
        )
    )
}
