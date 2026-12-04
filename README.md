# HotelConnect — Gestion Hôtelière Mobile

Application mobile Flutter permettant aux clients de l'Hôtel Sahara Beach (Sousse) de centraliser leurs services : réservation de chambres, room service, activités, réclamations, facture, fidélité, avis et QR Code de chambre.

---

## Présentation

**Que fait l'application ?**
HotelConnect est une application mobile complète qui permet à un client d'hôtel de :
- Réserver une chambre avec vérification de disponibilité.
- Commander des services (room service, activités) avec gestion des places.
- Soumettre des réclamations.
- Consulter sa facture en temps réel (avec réductions fidélité).
- Gagner et utiliser des points de fidélité.
- Marquer des chambres en favoris.
- Laisser des avis et notes.
- Afficher un QR Code (clé de chambre virtuelle).
- Effectuer un check-in / check-out simulé.
- Basculer entre mode sombre et mode clair.

**Pour quel public ?**
Les clients de l'Hôtel Sahara Beach (Sousse, Tunisie), en particulier les jeunes adultes et touristes.

---

## Environnement

| Élément | Version requise |
| :--- | :--- |
| **Flutter SDK** | 3.16+ (stable) |
| **Dart SDK** | 3.2+ |
| **Android Studio** | 2023.1+ (ou VS Code) |
| **JDK** | 17+ |
| **Android SDK** | API 33+ |
| **Système** | Windows / macOS / Linux |
| **Appareil de test** | Émulateur Android ou smartphone physique |

**Dépendances principales** (`pubspec.yaml`) :
```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.2.2
  animate_do: ^3.3.4
  google_fonts: ^6.2.1
  qr_flutter: ^4.1.0