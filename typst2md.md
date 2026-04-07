# typst2md.sh - Convertisseur Typst vers Markdown pour RAG

## Description

Script bash compatible macOS permettant de convertir des documents Typst (`.typ`) en fichiers Markdown (`.md`) optimisés pour l'ingestion dans un système RAG (AnythingLLM ou similaire).

Le script extrait les métadonnées des en-têtes Typst `myCompany.with(...)` et convertit le contenu en Markdown structuré, facilitant la vectorisation par le RAG.

## Usage

```bash
# Rendre exécutable (une seule fois)
chmod +x typst2md.sh

# Convertir tous les fichiers .typ d'un dossier
./typst2md.sh /chemin/vers/docs /chemin/vers/sortie

# Depuis le dossier contenant les .typ (sortie dans ./md_output)
./typst2md.sh . ./md_output

# Avec les paramètres par défaut
./typst2md.sh
```

## Fonctionnalités

### 1. Extraction des métadonnées

Le script extrait les informations de l'en-tête `#show: myCompany.with(...)` :

| Champ Typst | Traitement |
|-------------|------------|
| `name` | Conservé tel quel |
| `title` | Ajout de "de la société myCompany" |
| `doctype` | Converti en libellé complet (voir ci-dessous) |
| `levelDiff` | Niveau de diffusion |
| `description` | Gère les descriptions multi-lignes |
| `lstModif` | Extraction date création + date document |
| `lstRef` | Liste des références |
| `lstGlossaire` | Glossaire des termes |
| `datePeremption` | Date de péremption |

### 2. Conversion des types de documents

| Code | Libellé |
|------|---------|
| `PL` | Politique |
| `PR` | Procédure |
| `RF` | Doc de référence |
| `RH` | Doc de référence RH |
| `AU` | Audit |
| `FE` | Fiche d'enregistrement |

### 3. Extraction des dates

- **Date de création** : première date du tableau `lstModif`
- **Date du document** : dernière date du tableau `lstModif` (dernière modification)

### 4. Génération du fichier Markdown

#### En-tête YAML (front matter)

```yaml
---
title: "Titre du document de la société myCompany"
name: "PL-NomDocument"
type: "Politique"
entreprise: "myCompany
niveau_diffusion: "D2 - Interne"
description: "Description du document..."
date_creation: "14/12/2020"
date_document: "15/09/2024"
date_peremption: "31/10/2026"
---
```

#### Premier paragraphe (métadonnées lisibles)

Format liste pour une meilleure vectorisation :

```markdown
# Titre du document de la société myCompany

- Titre : Titre du document de la société myCompany
- Type de document : Politique
- Entreprise : myCompany
- Niveau de diffusion : D2 - Interne
- Description : Description du document...
- Date de création : 14/12/2020
- Date du document : 15/09/2024
- Date de péremption : 31/10/2026
```

### 5. Conversion du contenu

#### Titres

| Typst | Markdown |
|-------|----------|
| `= Titre` | `## Titre` |
| `== Sous-titre` | `### Sous-titre` |
| `=== Sous-sous-titre` | `#### Sous-sous-titre` |

#### Listes

| Typst | Markdown |
|-------|----------|
| `- item` | `- item` |
| `+ item` | `1. item` |

#### Tableaux

Conversion des blocs `#figure(...)[#table(...)]` en tableaux Markdown :

```markdown
| Colonne 1 | Colonne 2 | Colonne 3 |
|-----------|-----------|-----------|
| valeur 1  | valeur 2  | valeur 3  |
```

Gestion des cas spéciaux :
- Cellules vides `""`
- Cellules avec fonctions `[#tlpred()]`
- Valeurs multi-lignes (jointes avec ` / `)

#### Images

```typst
#figure()[
  #rect(stroke: 0.2pt,image(width: 100%,"asset/image.png"))
]
```

Devient :

```markdown
![](asset/image.png)
```

### 6. Remplacements automatiques

#### Références au document

| Expression | Remplacement |
|------------|--------------|
| `Ce document` | `Le document "Titre"` |
| `Cette procédure` | `La procédure "Titre"` |
| `Cette politique` | `La politique "Titre"` |
| `Le présent document` | `Le document "Titre"` |
| `à ce document` | `au document "Titre"` |

#### Fonctions TLP (Traffic Light Protocol)

| Typst | Markdown |
|-------|----------|
| `#tlpred()` | `TLP-RED` |
| `#tlpamber()` | `TLP-AMBER` |
| `#tlpgreen()` | `TLP-GREEN` |
| `#tlpclear()` | `TLP-CLEAR` |

#### Fonctions PAP (Permissible Actions Protocol)

| Typst | Markdown |
|-------|----------|
| `#papred()` | `PAP-RED` |
| `#papamber()` | `PAP-AMBER` |
| `#papgreen()` | `PAP-GREEN` |
| `#papclear()` | `PAP-CLEAR` |

### 7. Éléments supprimés

- `#pagebreak()` : sauts de page
- `#import ...` : imports de modules
- `// commentaires` : commentaires Typst

### 8. Gestion des valeurs multi-lignes

Le script gère les valeurs sur plusieurs lignes dans :

- Le champ `description`
- Les cellules du tableau `lstModif`
- Les cellules des tableaux du contenu

Les retours à la ligne sont convertis en ` / ` pour rester sur une seule ligne.

## Structure de sortie

```
md_output/
├── asset/              # Copie du dossier asset (images)
├── Document1.md
├── Document2.md
└── ...
```

## Prérequis

- macOS ou Linux
- Bash 4+
- awk (BSD ou GNU)

## Compatibilité macOS

Le script utilise `LC_ALL=C` pour les appels `awk` afin d'éviter les erreurs d'encodage avec les caractères UTF-8 (accents, etc.).

## Exemple de conversion

### Entrée (fichier.typ)

```typst
#show: myCompany.with(
  name: "PL-Securite",
  doctype: "PL",
  levelDiff: "D2 - Interne",
  title: "Politique de Sécurité",
  description: "Ce document définit les règles de sécurité.",
  lstModif: (
    "1.0","14/12/2020","Création","Admin",
    "2.0","15/09/2024","Mise à jour","Admin"
  ),
  datePeremption: "31/12/2026"
)

= Introduction

Ce document présente les règles de sécurité.

== Niveaux de classification

#figure(
  align(center)[#table(
    columns: (50%, 50%),
    "Niveau","Description",
    [#tlpred()],"Confidentiel"
  )], kind: table,
)
```

### Sortie (fichier.md)

```markdown
---
title: "Politique de Sécurité de la société myCompany"
name: "PL-Securite"
type: "Politique"
entreprise: "myCompany"
niveau_diffusion: "D2 - Interne"
description: "Ce document définit les règles de sécurité."
date_creation: "14/12/2020"
date_document: "15/09/2024"
date_peremption: "31/12/2026"
---

# Politique de Sécurité de la société myCompany

- Titre : Politique de Sécurité de la société myCompany
- Type de document : Politique
- Entreprise : myCompany
- Niveau de diffusion : D2 - Interne
- Description : Ce document définit les règles de sécurité.
- Date de création : 14/12/2020
- Date du document : 15/09/2024
- Date de péremption : 31/12/2026

## Historique des modifications

| Version | Date | Modification | Auteur |
|---------|------|--------------|--------|
| 1.0 | 14/12/2020 | Création | Admin |
| 2.0 | 15/09/2024 | Mise à jour | Admin |

---

## Introduction

Le document "Politique de Sécurité" présente les règles de sécurité.

### Niveaux de classification

| Niveau | Description |
|--------|-------------|
| TLP-RED | Confidentiel |
```

## Auteur

Script développé pour la conversion de documentation Typst vers Markdown optimisé pour AnythingLLM.