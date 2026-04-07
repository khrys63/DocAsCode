# DocAsCode

Génération de documents d'entreprise au format PDF à partir de templates [Typst](https://typst.app/).

En complément, un script de conversion Typst → Markdown permet d'alimenter un RAG (AnythingLLM) en parallèle.

## Prérequis

- [Typst](https://typst.app/) 0.13.0+
- Bash 4+ (pour `typst2md.sh`)

## Structure du projet

```
DocAsCode/
├── go.sh                    # Compilation de tous les .typ en PDF
├── typst2md.sh              # Conversion .typ → .md pour RAG
├── template/
│   └── myCompany/
│       └── 0.1.0/
│           └── lib.typ      # Template myCompany
├── asset/
│   └── fonts/               # Polices utilisées par Typst
├── build/                   # PDF générés par go.sh
└── md_output/               # Markdown générés par typst2md.sh
```

## Créer un document

1. Créer un fichier `.typ` à la racine en important le template :

```typst
#import "template/myCompany/0.1.0/lib.typ": *

#show: myCompany.with(
  name: "PR-MonDocument",
  doctype: "PR",
  levelDiff: "D2 - Interne",
  title: "Ma Procédure",
  description: "Description du document.",
  lstModif: (
    "1.0","01/01/2025","Création","Auteur",
  ),
  datePeremption: "31/12/2026"
)

= Mon premier chapitre

Contenu du document...
```

2. Compiler en PDF :

```bash
./go.sh
```

Les PDF sont générés dans `./build/`.

## Types de documents (`doctype`)

| Code | Type |
|------|------|
| `PL` | Politique |
| `PR` | Procédure |
| `RF` | Doc de référence |
| `RH` | Doc de référence RH |
| `AU` | Audit |
| `FE` | Fiche d'enregistrement |

## Paramètres du template

| Paramètre | Description |
|-----------|-------------|
| `name` | Identifiant du document (ex: `PR-MonDoc`) |
| `doctype` | Type de document (voir tableau ci-dessus) |
| `title` | Titre complet |
| `levelDiff` | Niveau de diffusion (ex: `D2 - Interne`) |
| `description` | Description courte du document |
| `lstModif` | Historique : `"version","date","description","auteur"` (répété) |
| `lstRef` | Références : `"nom","url"` (répété, optionnel) |
| `lstGlossaire` | Glossaire : `"terme","définition"` (répété, optionnel) |
| `datePeremption` | Date de péremption au format `JJ/MM/AAAA` |

## Conversion Markdown pour RAG (annexe)

Pour alimenter un RAG en parallèle de la génération PDF :

```bash
# Convertir tous les .typ en .md
./typst2md.sh . ./md_output

# Ou avec des chemins personnalisés
./typst2md.sh /chemin/source /chemin/destination
```

Les fichiers Markdown générés incluent un front matter YAML avec toutes les métadonnées, optimisé pour la vectorisation.

Voir [typst2md.md](typst2md.md) pour la documentation complète du convertisseur.
