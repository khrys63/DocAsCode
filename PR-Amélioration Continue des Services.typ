#import "template/myCompany/0.1.0/lib.typ": *

#show: myCompany.with(
  name: "PR-Amélioration Continue des Services",
  doctype: "PR",
  levelDiff: "D2 - Interne",
  title: "Procédure d'Amélioration Continue des Services",
  description: "Procédure associée au Processus d'Amélioration des Services.",
  lstModif: (
    "0.1","09/04/2018","Création du document","Alice",
    "1.0","10/08/2020","MAJ 2020","John Doe",
    "2.0","05/04/2026","Nouveau template", "Rob"
  ),
  lstRef: (
    "Typst","https://typst.app/open-source/",
    "Typst GitHub","https://github.com/typst/typst",
  ),
  lstGlossaire: (
    "ISO","International Organization for Standardization",
    "PDCA","Plan Do Check Act"
  ),
  datePeremption: "30/04/2027"
)

= Contexte d'application et Objectifs

Cette procédure concerne l'Amélioration Continue des Services dans le cadre du Système de Management des Services mis en place au sein de myCompany.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed non risus. Suspendisse lectus tortor, dignissim sit amet, adipiscing nec, ultricies sed, dolor. Cras elementum ultrices diam. Maecenas ligula massa, varius a, semper congue, euismod non, mi. Proin porttitor, orci nec nonummy molestie, enim est eleifend mi, non fermentum diam nisl sit amet erat. Duis semper. Duis arcu massa, scelerisque vitae, consequat in, pretium a, enim. Pellentesque congue. Ut in risus volutpat libero pharetra tempor. Cras vestibulum bibendum augue. Praesent egestas leo in pede. Praesent blandit odio eu enim. Pellentesque sed dui ut augue blandit sodales. Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia Curae; Aliquam nibh. Mauris ac mauris sed pede pellentesque fermentum. Maecenas adipiscing ante non diam sodales hendrerit. 

== Sous chapitre

== Le cycle de Deming (PDCA)

Le cycle de Deming est le cycle minimaliste d'amélioration continue. Néanmoins, les 4 étapes PDCA (Plan>Do>Check>Act) sont fondamentales.

#figure(caption: [Roue de Deming])[
  #rect(stroke: 0.2pt,image(width: 80%,"asset/asc-fig1.png"))
]

Ceci est un exemple d'insertion d'une image.

= Un autre chapitre

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed non risus. Suspendisse lectus tortor, dignissim sit amet, adipiscing nec, ultricies sed, dolor. Cras elementum ultrices diam. Maecenas ligula massa, varius a, semper congue, euismod non, mi. Proin porttitor, orci nec nonummy molestie, enim est eleifend mi, non fermentum diam nisl sit amet erat. Duis semper. Duis arcu massa, scelerisque vitae, consequat in, pretium a, enim. Pellentesque congue. Ut in risus volutpat libero pharetra tempor. Cras vestibulum bibendum augue. Praesent egestas leo in pede. Praesent blandit odio eu enim. Pellentesque sed dui ut augue blandit sodales. Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia Curae; Aliquam nibh. Mauris ac mauris sed pede pellentesque fermentum. Maecenas adipiscing ante non diam sodales hendrerit. 

= Un chapitre avec un tableau

#figure(
  align(
    center,
  )[#table(
      columns: (50%, 50%), align: (left), 
"Col A","Col B",
"1-1","1-2",
"2-1","2-2"
    )], kind: table,
)

= Texte converti lors du passage en MD

Cette procédure.

Ce document.
