#!/bin/bash
#
# typst2md.sh - Convertisseur Typst vers Markdown pour ingestion RAG
# 
# Usage: ./typst2md.sh [dossier_source] [dossier_destination]
#        ./typst2md.sh                    # utilise le dossier courant et ./md_output
#
# Description:
#   Convertit les fichiers .typ en .md avec :
#   - Front matter YAML (métadonnées extraites de l'en-tête myCompany)
#   - Conversion des titres, listes, tableaux, images
#   - Remplacement des références "ce document" par le titre
#
# Prérequis macOS:
#   brew install gawk   (recommandé pour de meilleures performances)
#

set -euo pipefail

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration par défaut
SOURCE_DIR="${1:-.}"
OUTPUT_DIR="${2:-./md_output}"

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_debug() { [ "${DEBUG:-0}" = "1" ] && echo -e "${BLUE}[DEBUG]${NC} $1" || true; }

# Fonction pour extraire une valeur simple de l'en-tête Typst
# Gère les valeurs multi-lignes (description sur plusieurs lignes)
extract_value() {
    local content="$1"
    local key="$2"
    
    # Utiliser awk pour gérer les valeurs multi-lignes
    echo "$content" | LC_ALL=C awk -v key="$key" '
    BEGIN { capturing = 0; value = "" }
    
    # Ligne contenant la clé recherchée
    {
        # Pattern: key: "value" ou key: "value (début multi-ligne)
        regex = key ":[[:space:]]*\""
        if (match($0, regex)) {
            # Extraire depuis le premier guillemet après la clé
            line = substr($0, RSTART + RLENGTH)
            
            # Vérifier si la valeur se termine sur la même ligne (guillemet suivi de , ou fin)
            if (match(line, /^[^"]*",?[[:space:]]*$/)) {
                # Valeur mono-ligne
                sub(/".*$/, "", line)
                print line
                exit
            } else if (match(line, /"[[:space:]]*$/)) {
                # Valeur mono-ligne avec juste le guillemet fermant
                sub(/".*$/, "", line)
                print line
                exit
            } else {
                # Début de valeur multi-ligne
                capturing = 1
                value = line
                next
            }
        }
    }
    
    # Continuation de la valeur multi-ligne
    capturing == 1 {
        # Chercher le guillemet fermant suivi de virgule ou fin de ligne
        if (match($0, /"[[:space:]]*,?[[:space:]]*$/)) {
            # Fin de la valeur
            line = $0
            sub(/".*$/, "", line)
            value = value " " line
            # Nettoyer les espaces multiples
            gsub(/[[:space:]]+/, " ", value)
            gsub(/^ +| +$/, "", value)
            print value
            exit
        } else {
            value = value " " $0
        }
    }
    '
}

# Fonction pour extraire une liste (lstModif, lstRef, lstGlossaire)
# Compatible macOS (BSD sed) et Linux (GNU sed)
# Gère les valeurs multi-lignes dans les cellules
extract_list() {
    local content="$1"
    local key="$2"
    
    # Utiliser awk pour extraire le bloc et gérer les valeurs multi-lignes
    echo "$content" | LC_ALL=C awk -v key="$key" '
    BEGIN { 
        capturing = 0
        in_string = 0
        current_value = ""
    }
    
    # Début du bloc key: (
    $0 ~ key":[[:space:]]*\\(" { 
        capturing = 1
        # Retirer tout avant la parenthèse ouvrante
        sub(/.*\(/, "")
    }
    
    capturing == 1 {
        # Parcourir caractère par caractère
        line = $0
        for (i = 1; i <= length(line); i++) {
            c = substr(line, i, 1)
            
            if (in_string == 0) {
                # Pas dans une chaîne
                if (c == "\"") {
                    # Début de chaîne
                    in_string = 1
                    current_value = ""
                } else if (c == ")") {
                    # Fin du bloc
                    capturing = 0
                    break
                }
            } else {
                # Dans une chaîne
                if (c == "\"") {
                    # Fin de chaîne - afficher la valeur
                    # Remplacer les retours à la ligne par " / "
                    gsub(/\n/, " / ", current_value)
                    # Nettoyer les espaces multiples
                    gsub(/[[:space:]]+/, " ", current_value)
                    gsub(/^ +| +$/, "", current_value)
                    print current_value
                    in_string = 0
                    current_value = ""
                } else {
                    current_value = current_value c
                }
            }
        }
        # Si encore dans une chaîne, ajouter un retour à la ligne
        if (in_string == 1) {
            current_value = current_value "\n"
        }
    }
    '
}

# Fonction pour formater l'historique en tableau markdown
format_history() {
    local -a items=("$@")
    local count=${#items[@]}
    
    if [ $count -eq 0 ]; then
        return
    fi
    
    echo "| Version | Date | Modification | Auteur |"
    echo "|---------|------|--------------|--------|"
    
    local i=0
    while [ $i -lt $count ]; do
        local version="${items[$i]:-}"
        local date="${items[$((i+1))]:-}"
        local modif="${items[$((i+2))]:-}"
        local auteur="${items[$((i+3))]:-}"
        echo "| $version | $date | $modif | $auteur |"
        i=$((i+4))
    done
}

# Fonction pour formater les références en liste
format_references() {
    local -a items=("$@")
    local count=${#items[@]}
    
    if [ $count -eq 0 ]; then
        return
    fi
    
    local i=0
    while [ $i -lt $count ]; do
        local nom="${items[$i]:-}"
        local url="${items[$((i+1))]:-}"
        echo "- $nom : $url"
        i=$((i+2))
    done
}

# Fonction pour formater le glossaire en liste
format_glossary() {
    local -a items=("$@")
    local count=${#items[@]}
    
    if [ $count -eq 0 ]; then
        return
    fi
    
    local i=0
    while [ $i -lt $count ]; do
        local terme="${items[$i]:-}"
        local definition="${items[$((i+1))]:-}"
        echo "- $terme : $definition"
        i=$((i+2))
    done
}

# Fonction pour convertir un bloc figure/table Typst en Markdown
convert_figure_block() {
    local block="$1"
    
    # Vérifier si c'est une image
    if echo "$block" | grep -q "image("; then
        local img_path
        img_path=$(echo "$block" | grep -oE 'image\([^"]*"[^"]+' | grep -oE '"[^"]+' | tr -d '"' | head -1)
        if [ -n "$img_path" ]; then
            echo "![]($img_path)"
            return
        fi
    fi
    
    # Vérifier si c'est un tableau
    if echo "$block" | grep -q "#table" && echo "$block" | grep -q "kind: table"; then
        
        # Déterminer le nombre de colonnes
        local num_cols
        num_cols=$(echo "$block" | grep -oE 'columns:[[:space:]]*\([^)]+\)' | grep -oE '[0-9]+%' | wc -l | tr -d ' ')
        if [ "$num_cols" -eq 0 ]; then
            num_cols=3
        fi
        
        # Extraire les cellules avec awk - gère "valeur" et [contenu]
        local -a cells=()
        while IFS= read -r cell; do
            cell=$(echo "$cell" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
            # Accepter les cellules vides (marquées par __EMPTY__)
            if [ "$cell" = "__EMPTY__" ]; then
                cells+=("")
            elif [ -n "$cell" ]; then
                cells+=("$cell")
            fi
        done < <(echo "$block" | LC_ALL=C awk -v num_cols="$num_cols" '
        BEGIN {
            in_string = 0
            in_bracket = 0
            current = ""
            bracket_depth = 0
            found_table = 0
            skip_next = 0
        }
        {
            line = $0
            
            # Chercher le début de #table(
            if (found_table == 0 && match(line, /#table\(/)) {
                found_table = 1
                line = substr(line, RSTART + RLENGTH)
            }
            
            if (found_table == 0) next
            
            for (i = 1; i <= length(line); i++) {
                c = substr(line, i, 1)
                
                # Ignorer les définitions columns: et align:
                rest = substr(line, i)
                if (match(rest, /^columns:[[:space:]]*\([^)]*\)/)) {
                    i += RLENGTH - 1
                    continue
                }
                if (match(rest, /^align:[[:space:]]*\([^)]*\)/)) {
                    i += RLENGTH - 1
                    continue
                }
                
                if (in_string == 0 && in_bracket == 0) {
                    if (c == "\"") {
                        in_string = 1
                        current = ""
                    } else if (c == "[") {
                        in_bracket = 1
                        bracket_depth = 1
                        current = ""
                    } else if (c == ")") {
                        # Fin du #table()
                        found_table = 0
                        break
                    }
                } else if (in_string == 1) {
                    if (c == "\"") {
                        gsub(/\n/, " / ", current)
                        gsub(/[[:space:]]+/, " ", current)
                        gsub(/^ +| +$/, "", current)
                        # Marquer les cellules vides
                        if (current == "") {
                            print "__EMPTY__"
                        } else {
                            print current
                        }
                        in_string = 0
                        current = ""
                    } else {
                        current = current c
                    }
                } else if (in_bracket == 1) {
                    if (c == "[") {
                        bracket_depth++
                        current = current c
                    } else if (c == "]") {
                        bracket_depth--
                        if (bracket_depth == 0) {
                            # Remplacer les fonctions TLP/PAP
                            gsub(/#tlpred\(\)/, "TLP-RED", current)
                            gsub(/#tlpamber\(\)/, "TLP-AMBER", current)
                            gsub(/#tlpgreen\(\)/, "TLP-GREEN", current)
                            gsub(/#tlpclear\(\)/, "TLP-CLEAR", current)
                            gsub(/#papred\(\)/, "PAP-RED", current)
                            gsub(/#papamber\(\)/, "PAP-AMBER", current)
                            gsub(/#papgreen\(\)/, "PAP-GREEN", current)
                            gsub(/#papclear\(\)/, "PAP-CLEAR", current)
                            gsub(/\n/, " / ", current)
                            gsub(/[[:space:]]+/, " ", current)
                            gsub(/^ +| +$/, "", current)
                            print current
                            in_bracket = 0
                            current = ""
                        } else {
                            current = current c
                        }
                    } else {
                        current = current c
                    }
                }
            }
            if (in_string == 1 || in_bracket == 1) {
                current = current "\n"
            }
        }
        ')
        
        local cell_count=${#cells[@]}
        if [ $cell_count -eq 0 ]; then
            return
        fi
        
        # Générer l'en-tête
        local header=""
        local separator=""
        for ((i=0; i<num_cols && i<cell_count; i++)); do
            header+="| ${cells[$i]} "
            separator+="|---"
        done
        header+="|"
        separator+="|"
        
        echo ""
        echo "$header"
        echo "$separator"
        
        # Générer les lignes de données
        local row=""
        local col=0
        for ((i=num_cols; i<cell_count; i++)); do
            row+="| ${cells[$i]} "
            col=$((col + 1))
            if [ $col -eq $num_cols ]; then
                row+="|"
                echo "$row"
                row=""
                col=0
            fi
        done
        
        # Ligne incomplète
        if [ $col -gt 0 ]; then
            while [ $col -lt $num_cols ]; do
                row+="| "
                col=$((col + 1))
            done
            row+="|"
            echo "$row"
        fi
        echo ""
        return
    fi
}

# Fonction principale de conversion d'un fichier
convert_file() {
    local input_file="$1"
    local output_file="$2"
    
    local filename
    filename=$(basename "$input_file" .typ)
    
    log_info "Conversion de $filename.typ..."
    
    # Lire le contenu complet
    local content
    content=$(cat "$input_file")
    
    # Trouver la fin de l'en-tête myCompany.with(...)
    local header_end_line
    header_end_line=$(echo "$content" | grep -n "^)" | head -1 | cut -d: -f1)
    
    if [ -z "$header_end_line" ]; then
        log_warn "  En-tête myCompany non trouvé, traitement du fichier complet"
        header_end_line=1
    fi
    
    # Extraire l'en-tête et le corps
    local header
    header=$(echo "$content" | head -n "$header_end_line")
    
    local body
    body=$(echo "$content" | tail -n +"$((header_end_line + 1))")
    
    # Extraction des métadonnées
    local name title doctype levelDiff description datePeremption
    name=$(extract_value "$header" "name")
    title=$(extract_value "$header" "title")
    doctype=$(extract_value "$header" "doctype")
    levelDiff=$(extract_value "$header" "levelDiff")
    description=$(extract_value "$header" "description")
    datePeremption=$(extract_value "$header" "datePeremption")
    
    # Si title est vide, utiliser name
    if [ -z "$title" ]; then
        title="$name"
    fi
    
    # Extraction des listes
    local -a lstModif=()
    local -a lstRef=()
    local -a lstGlossaire=()
    
    while IFS= read -r item; do
        [ -n "$item" ] && lstModif+=("$item")
    done < <(extract_list "$header" "lstModif")
    
    while IFS= read -r item; do
        [ -n "$item" ] && lstRef+=("$item")
    done < <(extract_list "$header" "lstRef")
    
    while IFS= read -r item; do
        [ -n "$item" ] && lstGlossaire+=("$item")
    done < <(extract_list "$header" "lstGlossaire")
    
    # ============================================
    # TRAITEMENT DU CORPS
    # ============================================
    
    local temp_body
    temp_body=$(mktemp)
    
    local in_figure=0
    local figure_content=""
    
    # Traiter ligne par ligne
    while IFS= read -r line || [ -n "$line" ]; do
        # Début d'une figure
        if [[ "$line" =~ ^#figure ]]; then
            in_figure=1
            figure_content="$line"
            
            # Cas d'une figure sur une seule ligne (rare mais possible)
            if [[ "$line" =~ \)$ ]] || [[ "$line" =~ \]$ ]]; then
                # Vérifier si c'est vraiment fermé (compter parens et crochets)
                local open_p=$(echo "$line" | tr -cd '(' | wc -c)
                local close_p=$(echo "$line" | tr -cd ')' | wc -c)
                local open_b=$(echo "$line" | tr -cd '[' | wc -c)
                local close_b=$(echo "$line" | tr -cd ']' | wc -c)
                if [ "$open_p" -eq "$close_p" ] && [ "$open_b" -eq "$close_b" ]; then
                    convert_figure_block "$figure_content" >> "$temp_body"
                    in_figure=0
                    figure_content=""
                fi
            fi
            continue
        fi
        
        # Dans une figure
        if [ $in_figure -eq 1 ]; then
            figure_content+=$'\n'"$line"
            
            # Fin de la figure : ligne qui est juste ")" ou "]"
            if [[ "$line" =~ ^\)[[:space:]]*$ ]] || [[ "$line" =~ ^\][[:space:]]*$ ]]; then
                convert_figure_block "$figure_content" >> "$temp_body"
                in_figure=0
                figure_content=""
            fi
            continue
        fi
        
        # Lignes normales - appliquer les transformations
        local processed_line="$line"
        
        # Conversion des titres
        if [[ "$processed_line" =~ ^===\ +(.*)$ ]]; then
            processed_line="#### ${BASH_REMATCH[1]}"
        elif [[ "$processed_line" =~ ^==\ +(.*)$ ]]; then
            processed_line="### ${BASH_REMATCH[1]}"
        elif [[ "$processed_line" =~ ^=\ +(.*)$ ]]; then
            processed_line="## ${BASH_REMATCH[1]}"
        fi
        
        # Conversion des listes numérotées
        if [[ "$processed_line" =~ ^[[:space:]]*\+[[:space:]]+(.*)$ ]]; then
            processed_line="1. ${BASH_REMATCH[1]}"
        fi
        
        # Remplacement des références au document avec type et guillemets
        # Cas avec "à ce/cette" -> "au/à la"
        processed_line="${processed_line//à ce document/au document \"$title\"}"
        processed_line="${processed_line//à cette procédure/à la procédure \"$title\"}"
        processed_line="${processed_line//à cette politique/à la politique \"$title\"}"
        # Cas standards
        processed_line="${processed_line//Ce document/Le document \"$title\"}"
        processed_line="${processed_line//ce document/le document \"$title\"}"
        processed_line="${processed_line//Cette procédure/La procédure \"$title\"}"
        processed_line="${processed_line//cette procédure/la procédure \"$title\"}"
        processed_line="${processed_line//Cette politique/La politique \"$title\"}"
        processed_line="${processed_line//cette politique/la politique \"$title\"}"
        processed_line="${processed_line//Le présent document/Le document \"$title\"}"
        processed_line="${processed_line//le présent document/le document \"$title\"}"
        
        # Remplacement des fonctions TLP
        processed_line="${processed_line//#tlpred()/TLP-RED}"
        processed_line="${processed_line//#tlpamber()/TLP-AMBER}"
        processed_line="${processed_line//#tlpgreen()/TLP-GREEN}"
        processed_line="${processed_line//#tlpclear()/TLP-CLEAR}"
        
        # Remplacement des fonctions PAP
        processed_line="${processed_line//#papred()/PAP-RED}"
        processed_line="${processed_line//#papamber()/PAP-AMBER}"
        processed_line="${processed_line//#papgreen()/PAP-GREEN}"
        processed_line="${processed_line//#papclear()/PAP-CLEAR}"
        
        # Ignorer les imports
        if [[ "$processed_line" =~ ^#import ]]; then
            continue
        fi
        
        # Ignorer les sauts de page
        if [[ "$processed_line" =~ ^#pagebreak\(\) ]]; then
            continue
        fi
        
        # Supprimer les commentaires en fin de ligne
        processed_line="${processed_line%%//*}"
        
        echo "$processed_line" >> "$temp_body"
        
    done <<< "$body"
    
    # Lire le corps converti
    local converted_body
    converted_body=$(cat "$temp_body")
    rm -f "$temp_body"
    
    # ============================================
    # CONVERSION DU TYPE DE DOCUMENT
    # ============================================
    local doctype_full=""
    case "$doctype" in
        "PL") doctype_full="Politique" ;;
        "PR") doctype_full="Procédure" ;;
        "RF") doctype_full="Doc de référence" ;;
        "RH") doctype_full="Doc de référence RH" ;;
        "AU") doctype_full="Audit" ;;
        "FE") doctype_full="Fiche d'enregistrement" ;;
        *) doctype_full="$doctype" ;;
    esac
    
    # ============================================
    # EXTRACTION DE LA DATE DE CRÉATION ET DATE DU DOCUMENT
    # ============================================
    local date_creation=""
    local date_document=""
    local nb_modifs=${#lstModif[@]}
    
    if [ $nb_modifs -ge 2 ]; then
        # La date de création est le 2ème élément (index 1) de lstModif
        date_creation="${lstModif[1]}"
    fi
    
    if [ $nb_modifs -ge 4 ]; then
        # La date du document est la date de la dernière ligne
        # Chaque ligne a 4 éléments, donc la dernière date est à l'index (nb_modifs - 3)
        date_document="${lstModif[$((nb_modifs - 3))]}"
    fi
    
    # ============================================
    # GÉNÉRATION DU FICHIER MARKDOWN FINAL
    # ============================================
    
    {
        # Front matter YAML
        echo "---"
        echo "title: \"$title de la société myCompany\""
        echo "name: \"$name\""
        echo "type: \"$doctype_full\""
        echo "entreprise: \"myCompany\""
        echo "niveau_diffusion: \"$levelDiff\""
        echo "description: \"$description\""
        if [ -n "$date_creation" ]; then
            echo "date_creation: \"$date_creation\""
        fi
        if [ -n "$date_document" ]; then
            echo "date_document: \"$date_document\""
        fi
        echo "date_peremption: \"$datePeremption\""
        echo "---"
        echo ""
        
        # Premier paragraphe en liste
        echo "# $title de la société myCompany"
        echo ""
        echo "- Titre : $title de la société myCompany"
        echo "- Type de document : $doctype_full"
        echo "- Entreprise : myCompany"
        echo "- Niveau de diffusion : $levelDiff"
        echo "- Description : $description"
        if [ -n "$date_creation" ]; then
            echo "- Date de création : $date_creation"
        fi
        if [ -n "$date_document" ]; then
            echo "- Date du document : $date_document"
        fi
        echo "- Date de péremption : $datePeremption"
        echo ""
        
        # Historique des modifications
        if [ ${#lstModif[@]} -gt 0 ]; then
            echo "## Historique des modifications"
            echo ""
            format_history "${lstModif[@]}"
            echo ""
        fi
        
        # Références
        if [ ${#lstRef[@]} -gt 0 ]; then
            echo "## Documents de référence"
            echo ""
            format_references "${lstRef[@]}"
            echo ""
        fi
        
        # Glossaire
        if [ ${#lstGlossaire[@]} -gt 0 ]; then
            echo "## Glossaire"
            echo ""
            format_glossary "${lstGlossaire[@]}"
            echo ""
        fi
        
        echo "---"
        echo ""
        
        # Corps converti
        echo "$converted_body"
        
    } > "$output_file"
    
    log_info "  -> $(basename "$output_file") créé"
    return 0
}

# Point d'entrée principal
main() {
    echo ""
    log_info "╔════════════════════════════════════════════════════════════╗"
    log_info "║     Convertisseur Typst → Markdown pour RAG                ║"
    log_info "╚════════════════════════════════════════════════════════════╝"
    echo ""
    log_info "Source      : $SOURCE_DIR"
    log_info "Destination : $OUTPUT_DIR"
    echo ""
    
    # Vérifier le dossier source
    if [ ! -d "$SOURCE_DIR" ]; then
        log_error "Le dossier source '$SOURCE_DIR' n'existe pas."
        exit 1
    fi
    
    # Créer le dossier de destination
    mkdir -p "$OUTPUT_DIR"
    
    # Copier le dossier asset si présent
    if [ -d "$SOURCE_DIR/asset" ]; then
        log_info "Copie du dossier asset..."
        cp -r "$SOURCE_DIR/asset" "$OUTPUT_DIR/"
    fi
    
    # Compter les fichiers
    local count=0
    for f in "$SOURCE_DIR"/*.typ; do
        [ -f "$f" ] && count=$((count + 1)) || true
    done
    
    if [ $count -eq 0 ]; then
        log_warn "Aucun fichier .typ trouvé dans $SOURCE_DIR"
        exit 0
    fi
    
    log_info "Fichiers à convertir : $count"
    echo ""
    
    # Conversion de chaque fichier
    local converted=0
    local errors=0
    
    for input_file in "$SOURCE_DIR"/*.typ; do
        [ -f "$input_file" ] || continue
        
        local filename
        filename=$(basename "$input_file" .typ)
        local output_file="$OUTPUT_DIR/${filename}.md"
        
        if convert_file "$input_file" "$output_file"; then
            converted=$((converted + 1))
        else
            log_error "Erreur lors de la conversion de $filename"
            errors=$((errors + 1))
        fi
    done
    
    echo ""
    log_info "════════════════════════════════════════════════════════════"
    log_info "Conversion terminée !"
    log_info "  • Fichiers convertis : $converted"
    [ $errors -gt 0 ] && log_warn "  • Erreurs : $errors"
    log_info "  • Sortie : $OUTPUT_DIR/"
    log_info "════════════════════════════════════════════════════════════"
    echo ""
}

main "$@"