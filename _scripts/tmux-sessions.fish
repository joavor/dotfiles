#!/usr/bin/env fish

# Ensure that the folder containing this script is in path and add the following in tmux.conf
#   set -s command-alias[100] tmux-sessions='display-popup -w 50% -h 50% "tmux-sessions.fish"'
#   bind-key -r f tmux-sessions

# Allow the user to select a directory in the projects folder using a fuzzy finder
set -g container_color (set_color -o red)
set -g apto_color (set_color -o blue)
set -g personal_color (set_color -o green)
set -g dim (set_color 888)
set -g reset (set_color normal)

function get_items_from_directory
    test -d $argv[1]; or return
    
    find $argv[1] -mindepth 1 -maxdepth 1 -type d | while read -l path
        set -l parent_name (basename (dirname $path))
        set -l dir_name (basename $path)
        
        set -l color $reset
        if string match -q "*/projects/apto-as*" "$path"
            set color $apto_color
        else if string match -q "*projects/personal*" "$path"
            set color $personal_color
        else if string match -q "*containers*" "$path"
            set color $container_color
        else if string match -q "*tmp/session*" "$path"
            set color $dim
        end
        
        # Check for optional filter (argv[2])
        if test -z "$argv[2]"; or string match -q "$argv[2]*" (basename "$path")
            set -l p_padded (string pad -r -w 24 "$parent_name")
            set -l n_padded (string pad -r -w 24 "$dir_name")
            
            # Field 1: The fancy display with path aligned right
            set -l display "$color$p_padded$reset $n_padded $dim$path$reset"
            
            # Field 2: The actual path (the result we want)
            printf "%s\t%s\n" "$display" "$path"
        end
    end
end

function get_custom_item
    set -l parent (string pad -r -w 24 "")
    set -l name (string pad -r -w 24 $argv[1])
    set -l display "$parent $name"
    
    # If a path (argv[2]) is provided, return that. 
    # Otherwise, return the display name (argv[1]).
    set -l return_val $argv[2]
    if test -z "$return_val"
        set return_val $argv[1]
    end
    
    printf "%s\t%s\n" "$display" "$return_val"
end

set selected (
    begin
        get_custom_item "(home)" $HOME
        get_custom_item "(create temporary session)" "(create temporary session)"
        get_custom_item "(system monitor)" "(system monitor)"
        get_items_from_directory ~/Development/projects/apto-as/
        get_items_from_directory ~/Development/projects/personal/
        get_items_from_directory ~/Development/containers/
        get_items_from_directory /tmp/ "session."
    end | fzf \
        --ansi \
        --delimiter=\t \
        --with-nth=1 \
        --preview-window='right:25%' \
        --preview='eza -T --group-directories-first --icons=always --color=always --git --level=1 {-1} 2>/dev/null || echo "No preview available"'
)

# Extract only the value after the tab
set selected (string split -f2 \t -- "$selected")

# The name of the session should be the selected directory name
set selected_name (basename "$selected" | tr . _)

# A command to run after the session is created
# Will only be run on create
set command ""

if [ "$selected_name" = "(home)" ]
    set selected "~"
else if [ "$selected_name" = "(create temporary session)" ]
    set selected ( mktemp -d /tmp/session.XXXXXX )
    set selected_name ( basename $selected | tr . _ )
else if [ "$selected_name" = "(system monitor)" ]
    set command btop
end

if test -n "$selected_name"
    if tmux has-session -t="$selected_name" 2>/dev/null
        # The session already exists, attach to it
        if [ "$command" != "" ]
            tmux send-keys -t $selected_name "$command" C-m
        end
        tmux switch-client -t $selected_name
        tmux display "Switched to session '$selected_name'"
    else
        # The session does not exist, create a new one
        tmux new-session -ds "$selected_name" -c "$selected"
        if test -e "$selected/.tmux.sh"
            tmux send-keys -t $selected_name "$selected/.tmux.sh" C-m
        end
        if [ "$command" != "" ]
            tmux send-keys -t $selected_name "$command" C-m
        end
        tmux switch-client -t $selected_name
        tmux display "Created session '$selected_name'"
    end

end

exit 0
