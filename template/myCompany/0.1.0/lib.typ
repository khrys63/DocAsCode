// fonctions
#let color-template = rgb("#1ba0e7")
#let primary-color = color-template
#let block-color = primary-color.lighten(90%)
#let body-color = primary-color.lighten(80%)
#let header-color = primary-color.lighten(65%)
#let fill-color = primary-color.lighten(50%)
#let lining(it) = text(number-type: "lining", it)

#let rsmsi = "Pat"
#let rssi = "Rob"
#let ceo = "John Doe"

#let page-number() = (
  context {
    counter(page).display(
      "1/1",
      both: true,
    )
  }
)

#let doc-type(val) = (
  context {
    if val == "PL" { text("Politique")}
    if val == "PR" { text("Procédure")}
    if val == "RF" { text("Doc de référence")}
    if val == "RH" { text("Doc de référence RH")}
    if val == "AU" { text("Audit")}
    if val == "FE" { text("Fiche d'enregistrement")}
  }
)

#let validBLock(redacRole, redacName, verifRole, verifName, approbRole, approName) = (
  context {
    text(fill: primary-color,1.4em,weight: "bold",[Validation])
  
    figure(
      align(
        center,
      )[#table(
        rows: (15pt, 20pt, 20pt, 80pt),
        columns: (33%, 34%, 33%), align: (horizon, horizon, horizon,), fill: white,
        table.cell(align: center, fill: header-color)[#emph[#strong[Rédacteur];];], table.cell(align: center, fill: header-color)[#emph[#strong[Vérificateur];];], table.cell(align: center, fill: header-color)[#emph[#strong[Approbateur];];],
        table.cell(align: center + horizon)[#emph[#redacRole];], table.cell(align: center + horizon)[#emph[#verifRole];], table.cell(align: center + horizon)[#emph[#approbRole]], 
        table.cell(align: center+ horizon)[#emph[#redacName];], table.cell(align: center+ horizon)[#emph[#verifName];], table.cell(align: center+ horizon)[#emph[#approName];], 
        table.cell(align: center)[], table.cell(align: center)[], table.cell(align: center)[],
      )], kind: table,
    )

    pagebreak()
  }
)

#let tlpred() = {
  set text(fill: red)
  rect(fill: black,inset: 4pt,radius: 0pt,[TLP:RED],)
}
#let tlpamber() = {
  set text(fill: yellow)
  rect(fill: black,inset: 4pt,radius: 0pt,[TLP:AMBER],)
}
#let tlpgreen() = {
  set text(fill: green)
  rect(fill: black,inset: 4pt,radius: 0pt,[TLP:GREEN],)
}
#let tlpclear() = {
  set text(fill: white)
  rect(fill: black,inset: 4pt,radius: 0pt,[TLP:CLEAR],)
}
#let papred() = {
  set text(fill: red)
  rect(fill: black,inset: 4pt,radius: 0pt,[PAP:RED],)
}
#let papamber() = {
  set text(fill: yellow)
  rect(fill: black,inset: 4pt,radius: 0pt,[PAP:AMBER],)
}
#let papgreen() = {
  set text(fill: green)
  rect(fill: black,inset: 4pt,radius: 0pt,[PAP:GREEN],)
}
#let papclear() = {
  set text(fill: white)
  rect(fill: black,inset: 4pt,radius: 0pt,[PAP:CLEAR],)
}
// template
#let myCompany(
  name: "",
  title: "",
  description: "",
  doctype: "",
  levelDiff: "",
  listDif: "Interne",
  datePeremption: "",
  lstModif: (
      "","","",""
  ),
  lstRef: (
    "",""
  ),
  lstGlossaire: (
    "",""
  ),
  urldoc: "https://intranet.myCompany.local/documentation",
  logo: "asset/myCompany.svg",
  copyright: "© myCompany - Propriété exclusive de myCompany. Reproduction interdite.",
  body-font: "Calibri",
  number-style: "old-style",
  validationBlock: "false",
  redacRole : "RSMSI",
  redacName : rsmsi,  
  verifRole : "RSSI",
  verifName : rssi,  
  approbRole : "Président myCompany",
  approName : ceo,
  body
) = {
  set document(title: title)
  set text(lang: "fr")
  set text(font: body-font, number-type: number-style, size: 11pt)

  set page(
    "a4",
    margin: (right:1.5cm, left: 1.5cm, top: 3cm, bottom: 2.2cm),
    footer: [
      #line(length: 100%, stroke: 0.5pt)
      #place(
        left,
        dy: 4pt,
        text(size: 10pt)[
          #text(style: "italic",copyright)

          #name
        ],
      )
      #place(
        right,
        dy: 4pt,
        text(size: 10pt)[
          #levelDiff

          Page #page-number()
        ],
      )
    ],
    header: [
      #figure(
        align(
          center,
        )[#table(
            columns: (25%, 55%, 20%), 
            align: (center + horizon), 
            fill: white,
            stroke: 0.6pt + black,
            table.hline(),
            [#image(logo, width: 100%)], 
            [#text(size: 14pt)[#strong[#title;]]],
            [#strong[#doctype];
            
            #doc-type(doctype);],
          )], kind: table,
      )
    ],
    numbering: (n, ..) => [#text(number-type: "lining")[#n]],
    number-align: center
  )

  set list(marker: ([-], [• ], [‣]), indent: 8pt, body-indent:1em)
  set enum(indent: 8pt, body-indent:0.5em)

  // réglage des titres
  set heading(numbering: (..n) =>
    text(number-type: "lining", numbering("1.1  ", ..n))
  )
  show heading: set text(fill: primary-color)
  show heading: set block(above: 2em, below: 1.5em)

  // réglages paragraphes
  set par(
    leading: 0.55em,
    spacing: 1.3em,
    justify: true
  )

  // on règle l'affichage des blocs de code
  show raw.where(block: true): block.with(
    fill: block-color,
    radius: 0.5em,
    inset: 1em,
    stroke: 0.1pt,
    width: 100%
  )

  // on règle l'affichage du code en ligne
  show raw.where(block: false): box.with(
    fill: block-color,
    inset: (x: 3pt, y: 0pt),
    outset: (y: 3pt),
    radius: 3pt,
  )

  // tableaux
  show table: set table(
    stroke: 0.6pt + primary-color,
    fill: (x, y) =>
      if y == 0 {
        body-color
      } else if calc.even(y) {
        block-color
      } else {
        none
      }
    ,
    inset: (x: 0.4em, y: 0.4em)
  )

  show table: set text(number-type: "lining")

  // réglages figures
  show figure: set block(breakable: true)
  show figure.where(kind: table): set figure(supplement: [Tabl.])
 
  show figure.caption: set text(8pt)

  if (doctype == "PL" or doctype == "PR" or doctype == "RF" or doctype == "AU" or doctype == "RH") {
    figure(
      align(
        center+ horizon,
      )[#table(
        rows: (40pt, 60pt, 100pt),
        columns: (25%, 75%), align: (center, center,), 
        table.cell(fill: header-color, colspan: 2)[#text(size: 20pt)[#doc-type(doctype) - myCompany]], 
        table.cell(colspan: 2)[#text(size: 22pt)[#strong[#title]]], 
        table.cell(fill: white)[#text(size: 11pt)[#strong[Objet / Synthèse]]], table.cell(align: left+horizon, fill: white)[#text(size: 11pt)[#description]],
      )], kind: table,
    )

    linebreak()
    if (doctype != "RH") {
      text[Pour toutes propositions d'amélioration du document : #link("mailto:quality@mycompany.com")[quality\@mycompany.com];]
      linebreak() 
    }
    linebreak() 

    figure(
      align(
        center,
      )[#table(
          columns: (25%, 75%), align: (center, left), fill: white,
          table.cell(align: center)[#strong[Niveau de diffusion]], [#levelDiff],
          table.cell(align: center)[#strong[Liste de Diffusion]], [#listDif], 
          table.cell(align: center)[#strong[Localisation]], [#urldoc],
        )], kind: table,
    )

    linebreak() 
    
    figure(
      align(
        center,
      )[#table(
          columns: (10%, 15%, 50%, 25%), align: (center, center, left, center,), 
          table.cell(fill: header-color)[#strong[Version];], table.cell(fill: header-color)[#strong[Date];], table.cell(fill: header-color, align: center)[#strong[Modifications];], table.cell(fill: header-color)[#strong[Rédacteur];], 
          ..lstModif,
          table.cell(align: center, colspan: 2)[#strong[Date de péremption];], table.cell(colspan: 2)[#datePeremption],
        )], kind: table,
    )

    linebreak() 
    pagebreak()
  }

  if validationBlock == "true" {
    validBLock(redacRole, redacName, verifRole, verifName, approbRole, approName)
  }

  if doctype == "AU" {
    text(fill: primary-color,1.4em,weight: "bold",[Validation])
  
    figure(
      align(
        center,
      )[#table(
        rows: (15pt, 55pt),
        columns: (33%, 34%, 33%), align: (center, center, center,), fill: white,
        table.cell(align: center, fill: header-color)[#emph[#strong[Auditeur];];], table.cell(align: center, fill: header-color)[#emph[#strong[Relecteur];];], table.cell(align: center, fill: header-color)[#emph[#strong[Approbateur];];]
      )], kind: table,
    )

    pagebreak()
  }

  if (doctype == "PL" or doctype == "PR" or doctype == "RF") {
    text(fill: primary-color,1.4em,weight: "bold",[Documents de références])

    figure(
      align(
        center,
      )[#table(
          columns: (40%, 60%), align: (left, left,), 
          table.cell(align: center, fill: header-color)[#strong[Libellé];], table.cell(align: center, fill: header-color)[#strong[Adresse];],
          ..lstRef 
        )], kind: table,
    )

    linebreak() 

    text(fill: primary-color,1.4em,weight: "bold",[Glossaire])

    figure(
      align(
        center,
      )[#table(
          columns: (25%, 75%), align: (left, left,), 
          table.cell(align: center, fill: header-color)[#strong[Terme / Acronyme];], table.cell(align: center, fill: header-color)[#strong[Définition];], 
          ..lstGlossaire
        )], kind: table,
    )

    pagebreak()
  }
  if (doctype == "PL" or doctype == "PR" or doctype == "RF" or doctype == "RH") {
    outline(indent: auto)

    pagebreak()
  }

  body

  if (doctype == "PL" or doctype == "PR" or doctype == "RF") {
    linebreak() 
    align(center, text(size: 9pt,"*** Fin du document ***"))
  }
}
