#!/bin/bash

# --- Konfigurasjon ---
ORG_URL="https://dev.azure.com/apto-oslo"
PROJECT="iCORE"
ITERATION_PATH="iCORE\\iCORE Web" # Bruk dobbel backslash

ITERATION=$1
if [ -n "$ITERATION" ]; then
    ITERATION_PATH="iCORE\\iCORE Web\\$ITERATION"
fi

# Bruk brukernavn fra første argument hvis det er oppgitt
USER_FILTER=$2
USER_CLAUSE=""

if [ -n "$USER_FILTER" ]; then
    USER_CLAUSE="AND [System.AssignedTo] CONTAINS '$USER_FILTER'"
fi

# Funksjon for å kjøre WIQL og returnere antall
get_count() {
    local states=$1
    local query="SELECT [System.Id]
                 FROM WorkItems 
                 WHERE [System.WorkItemType] = 'User Story' 
                 AND [System.IterationPath] UNDER '$ITERATION_PATH' 
                 AND [System.State] IN ($states)
                 $USER_CLAUSE"
    
    # Kjører kommandoen, undertrykker advarsler (2>/dev/null) og returnerer kun tallet
    az boards query --wiql "$query" --org "$ORG_URL" --project "$PROJECT" --query "length(@)" -o tsv 2>/dev/null
}

# Hent antall for de ulike grupperingene
# Merk: WIQL krever enkle anførselstegn rundt statuser i IN-klausulen
NOT_DONE=$(get_count "'New', 'Active', 'Resolved'")
DONE=$(get_count "'Closed'")

# Beregn totalt antall (ekskludert 'Removed' som forespurt)
TOTAL=$((NOT_DONE + DONE))

# Returner strengen i ønsket format
# echo "${DONE}/${TOTAL}"
echo "{\"notDone\": $NOT_DONE, \"done\": $DONE, \"total\": $TOTAL}"
