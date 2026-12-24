#!/bin/bash

##################################################
# VARIABLES
##################################################
# Name of the database where permissions, owners and paths are stored.
database="permissions_manjaro.db"
# Name of the database dedicated to KDE Plasma configuration files.
kde_database="permissions_manjaro_kde.db"
# Folder where the files will be saved.
backup_folder="config/Manjaro"
# Full path of files to save.
# Format: "source:dest" where source is a file and dest is a folder.
files=(
    ####################### User config files #######################
    "/home/${SUDO_USER}/.bashrc:${backup_folder}/${SUDO_USER}/"
    "/home/${SUDO_USER}/.config/htop/htoprc:${backup_folder}/${SUDO_USER}/.config/htop/"
    "/home/${SUDO_USER}/.config/libinput-gestures.conf:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.gitconfig:${backup_folder}/${SUDO_USER}/"
    "/home/${SUDO_USER}/.gnupg/gpg-agent.conf:${backup_folder}/${SUDO_USER}/.gnupg/"
    "/home/${SUDO_USER}/.gnupg/public.key:${backup_folder}/${SUDO_USER}/.gnupg/"
    "/home/${SUDO_USER}/.nanorc:${backup_folder}/${SUDO_USER}/"
    "/home/${SUDO_USER}/.p10k.zsh:${backup_folder}/${SUDO_USER}/"
    "/home/${SUDO_USER}/.ssh/config:${backup_folder}/${SUDO_USER}/.ssh/"
    "/home/${SUDO_USER}/.zshrc:${backup_folder}/${SUDO_USER}/"

    ########################### Ansible ###########################
    "/home/${SUDO_USER}/ansible/homelab/ansible.cfg:${backup_folder}/${SUDO_USER}/ansible/homelab/"
    "/home/${SUDO_USER}/ansible/homelab/inventory.ini:${backup_folder}/${SUDO_USER}/ansible/homelab/"
    "/home/${SUDO_USER}/ansible/homelab/update.yml:${backup_folder}/${SUDO_USER}/ansible/homelab/"

    "/home/${SUDO_USER}/ansible/auth-notify/ansible.cfg:${backup_folder}/${SUDO_USER}/ansible/auth-notify/"
    "/home/${SUDO_USER}/ansible/auth-notify/auth_fail_notify.j2:${backup_folder}/${SUDO_USER}/ansible/auth-notify/"
    "/home/${SUDO_USER}/ansible/auth-notify/auth-fail-notify.service:${backup_folder}/${SUDO_USER}/ansible/auth-notify/"
    "/home/${SUDO_USER}/ansible/auth-notify/deploy.yml:${backup_folder}/${SUDO_USER}/ansible/auth-notify/"
    "/home/${SUDO_USER}/ansible/auth-notify/inventory.ini:${backup_folder}/${SUDO_USER}/ansible/auth-notify/"

    ########################### Git Hooks ###########################
    # Pre commit
    "/home/${SUDO_USER}/.git-hooks/pre-commit:${backup_folder}/${SUDO_USER}/.git-hooks/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/01.check-for-private-key.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/02.check-for-env-files.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/03.check-for-credentials.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/04.remove-trailing-space.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/05.fix-end-of-files.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/06.format-go-files.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/07.validate-json-files.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    "/home/${SUDO_USER}/.git-hooks/pre-commit.d/08.validate-xml-files.hook:${backup_folder}/${SUDO_USER}/.git-hooks/pre-commit.d/"
    # Commit msg
    "/home/${SUDO_USER}/.git-hooks/commit-msg:${backup_folder}/${SUDO_USER}/.git-hooks/"
    "/home/${SUDO_USER}/.git-hooks/commit-msg.d/01.check-message.hook:${backup_folder}/${SUDO_USER}/.git-hooks/commit-msg.d/"
    # Post update
    "/home/${SUDO_USER}/.git-hooks/post-update:${backup_folder}/${SUDO_USER}/.git-hooks/"
    "/home/${SUDO_USER}/.git-hooks/post-update.d/01.update-server-info.hook:${backup_folder}/${SUDO_USER}/.git-hooks/post-update.d/"
    # Prepare commit message
    "/home/${SUDO_USER}/.git-hooks/prepare-commit-msg:${backup_folder}/${SUDO_USER}/.git-hooks/"
    "/home/${SUDO_USER}/.git-hooks/prepare-commit-msg.d/01.format-merge-msg.hook:${backup_folder}/${SUDO_USER}/.git-hooks/prepare-commit-msg.d/"

    ############################ System #############################
    "/etc/issue:${backup_folder}/etc/"
    "/etc/pacman.conf:${backup_folder}/etc/"
    "/etc/pam.d/system-auth:${backup_folder}/etc/pam.d/"
    "/etc/sudoers.d/timeout:${backup_folder}/etc/sudoers.d/"
    "/etc/sudoers.d/editor:${backup_folder}/etc/sudoers.d/"
    "/etc/udev/rules.d/99-custom.rules:${backup_folder}/etc/udev/"
    # Config for Nvidia graphic card
    #"/etc/optimus-manager/optimus-manager.conf:${backup_folder}/etc/optimus-manager/"
    #"/etc/X11/xorg.conf.d/10-optimus-manager.conf:${backup_folder}/etc/X11/xorg.conf.d/"
    "/etc/sddm.conf:${backup_folder}/etc/"
    "/etc/modprobe.d/nvidia-installer-disable-nouveau.conf:${backup_folder}/etc/"
    "/usr/lib/modprobe.d/nvidia-installer-disable-nouveau.conf:${backup_folder}/usr/lib/modprobe.d/"

    ####################### Root config files #######################
    "/root/.bashrc:${backup_folder}/root/"
    "/root/.config/htop/htoprc:${backup_folder}/root/"
    "/root/.nanorc:${backup_folder}/root/"
    "/root/.p10k.zsh:${backup_folder}/root/"
    "/root/.zshrc:${backup_folder}/root/"
)

# Full path of KDE Plasma 6 configuration files to save (optional if absent on disk).
# Hardware-specific, volatile, or sensitive files (kwinoutputconfig.json, kscreen,
# bluedevilglobalrc, kde.org/kwin.conf, konsolesshconfig, kwallet, klipper, plasma-nm,
# gwenviewrc/okularrc recent files, etc.) are intentionally excluded.
# Format: "source:dest" where source is a file and dest is a folder.
kde_files=(
    ################### KDE Plasma System Settings ###################
    "/home/${SUDO_USER}/.config/kdeglobals:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kwinrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kwinrulesrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kglobalshortcutsrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kcminputrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/touchpadxlibinputrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kxkbrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kscreenlockerrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/ksplashrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/ksmserverrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/krunnerrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/plasmarc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/plasmashellrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/plasma-org.kde.plasma.desktop-appletsrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kactivitymanagerdrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/plasma-localerc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/plasma_calendar_holiday_regions:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/ktimezonedrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/plasmanotifyrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/powerdevilrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/powermanagementprofilesrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kaccessrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/baloofilerc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kded5rc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kded6rc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kiorc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/kservicemenurc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/ktrashrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/filetypesrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/gtkrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/gtkrc-2.0:${backup_folder}/${SUDO_USER}/.config/"

    ##################### Core KDE Applications #####################
    "/home/${SUDO_USER}/.config/konsolerc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/dolphinrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/katerc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/katevirc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/spectaclerc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/arkrc:${backup_folder}/${SUDO_USER}/.config/"
    "/home/${SUDO_USER}/.config/okularpartrc:${backup_folder}/${SUDO_USER}/.config/"

    ####################### KDE System (SDDM) #######################
    "/etc/sddm.conf.d/kde_settings.conf:${backup_folder}/etc/sddm.conf.d/"
)

# Full path of KDE Plasma 6 configuration directories to save recursively (optional if absent).
# Format: "source_dir:dest_dir"
kde_folders=(
    "/home/${SUDO_USER}/.config/kdedefaults:${backup_folder}/${SUDO_USER}/.config/kdedefaults"
    "/home/${SUDO_USER}/.config/gtk-3.0:${backup_folder}/${SUDO_USER}/.config/gtk-3.0"
    "/home/${SUDO_USER}/.config/gtk-4.0:${backup_folder}/${SUDO_USER}/.config/gtk-4.0"
    "/home/${SUDO_USER}/.config/xsettingsd:${backup_folder}/${SUDO_USER}/.config/xsettingsd"
    "/home/${SUDO_USER}/.config/plasma-workspace/env:${backup_folder}/${SUDO_USER}/.config/plasma-workspace/env"
    "/home/${SUDO_USER}/.config/plasma-workspace/shutdown:${backup_folder}/${SUDO_USER}/.config/plasma-workspace/shutdown"
    "/home/${SUDO_USER}/.local/share/konsole:${backup_folder}/${SUDO_USER}/.local/share/konsole"
    "/home/${SUDO_USER}/.local/share/kwin/scripts:${backup_folder}/${SUDO_USER}/.local/share/kwin/scripts"
    "/home/${SUDO_USER}/.local/share/color-schemes:${backup_folder}/${SUDO_USER}/.local/share/color-schemes"
    "/home/${SUDO_USER}/.local/share/aurorae:${backup_folder}/${SUDO_USER}/.local/share/aurorae"
    "/home/${SUDO_USER}/.local/share/plasma:${backup_folder}/${SUDO_USER}/.local/share/plasma"
)


###################################################################################################################################
################################################## DO NOT MODIFY BELOW THIS LINE ##################################################
###################################################################################################################################


##################################################
# FUNCTIONS
##################################################
function backup_file(){
    local file_source="$1"
    local folder_dest="${2%/}/"
    local target_db="$3"
    local optional="${4:-false}"

    if [[ ! -f "$file_source" ]]; then
        if [[ "$optional" == "true" ]]; then
            echo "Skipping absent optional file: $file_source"
            return 0
        fi
        display_error "Source file does not exist: $file_source"
    fi

    # Format everything and add it to the database.
    # Format : file_permission ; file_group ; file_path ; folder_permission ; folder_group ; folder_path ; backup_file
    echo "$(stat -c "%a;%U:%G;%n" "$file_source");$(stat -c "%a;%U:%G;%n" "$(dirname "$file_source")");${folder_dest}$(basename "$file_source")" >> "$target_db"

    # Create destination folder.
    if [[ ! -e "$folder_dest" ]]; then
        if ! mkdir "$folder_dest" -m 755 -p; then
            display_error "An error occurred while creating $folder_dest"
        fi

        if ! chown "$SUDO_USER":"$SUDO_USER" "$folder_dest"; then
            display_error "An error occurred while chowning $folder_dest as $SUDO_USER"
        fi
    fi

    # Copy each file if it is different and newer preserving its attributes.
    if ! cp -uv --preserve=all "$file_source" "$folder_dest"; then
        display_error "An error occurred while copying $file_source to $folder_dest"
    fi

    return 0
}

function mkcp(){
    local entry="$1"
    local target_db="${2:-$database}"
    local optional="${3:-false}"
    local file_source="${entry%%:*}"
    local folder_dest="${entry#*:}"

    backup_file "$file_source" "$folder_dest" "$target_db" "$optional"
}

function mkcp_folder(){
    local entry="$1"
    local target_db="${2:-$kde_database}"
    local folder_source="${entry%%:*}"
    local folder_dest="${entry#*:}"
    folder_source="${folder_source%/}"
    folder_dest="${folder_dest%/}"

    if [[ ! -d "$folder_source" ]]; then
        echo "Skipping absent optional folder: $folder_source"
        return 0
    fi

    local src_file rel_path rel_dir dest_dir
    while IFS= read -r -d '' src_file; do
        rel_path="${src_file#"$folder_source"/}"
        rel_dir="$(dirname "$rel_path")"
        if [[ "$rel_dir" == "." ]]; then
            dest_dir="${folder_dest}/"
        else
            dest_dir="${folder_dest}/${rel_dir}/"
        fi
        backup_file "$src_file" "$dest_dir" "$target_db" "false"
    done < <(find "$folder_source" -type f -print0 | LC_ALL=C sort -z)

    return 0
}

function init_database {
    display_step "Resetting permission database"

    local db
    for db in "$database" "$kde_database"; do
        echo -n "" > "$db"
        if ! chmod 664 "$db"; then
            display_error "[init_database] An error occurred while chmod 664 to $db"
        fi

        if ! chown "$SUDO_USER":"$SUDO_USER" "$db"; then
            display_error "[init_database] An error occurred while chown $SUDO_USER to $db"
        fi
    done

    top_backup_folder=$(echo "$backup_folder" | cut -d'/' -f 1)
    if [ -d "$top_backup_folder" ]; then
        if ! rm -r "${top_backup_folder:?}/"; then
            display_error "[init_database] An error occurred while removing the folder ${top_backup_folder:?}/"
        fi
    fi

    display_success
}

function cleaning {
    display_step "Cleaning"
    if ! find "./$top_backup_folder" -type d -exec chmod 755 {} +; then
        display_error "[cleaning] An error occurred while setting 755 permission to backup folders"
    fi

    if ! find "./$top_backup_folder" -type f -exec chmod 664 {} +; then
        display_error "[cleaning] An error occurred while setting 664 permission to backup files"
    fi

    if ! chown -R "$SUDO_USER":"$SUDO_USER" "${top_backup_folder:?}/"; then
        display_error "[cleaning] An error occurred while chown $SUDO_USER to backup files"
    fi

    display_success
}

function display_step {
  echo -e "\n--------------------------------------------------------------------------------"
  echo -e "${blue_color}$1${reset_color}"
  echo -e "--------------------------------------------------------------------------------"
}

function display_error {
  echo -e "\n--------------------------------------------------------------------------------"
  echo -e "${red_background_color}$1${reset_background_color}"
  echo -e "--------------------------------------------------------------------------------\n"
  exit 1
}

function display_success {
  echo -e "${green_color}success${reset_color}"
}


##################################################
# INTERNAL VARIABLES
##################################################
# Variables for text color.
reset_color="\x1B[0m"
green_color="\x1B[32m"
blue_color="\x1B[34m"
reset_background_color="\x1B[49m"
red_background_color="\x1B[41m"


##################################################
# PROGRAM
##################################################
if [ "$EUID" -ne 0 ] || [ "$SUDO_USER" = "" ]; then
    display_error "Please run as your current user with sudo but not as root"
fi

# database cleaning
init_database

# Copy all files
display_step "Copying files"
for f in "${files[@]}"
do
    mkcp "$f" "$database" "false"
done
display_success

# Copy KDE configuration files and directories
display_step "Copying KDE configuration files"
for f in "${kde_files[@]}"
do
    mkcp "$f" "$kde_database" "true"
done
for d in "${kde_folders[@]}"
do
    mkcp_folder "$d" "$kde_database"
done
display_success

# Setting rights to the backup files
cleaning

echo -e "\n${green_color}Done${reset_color}"
exit 0
