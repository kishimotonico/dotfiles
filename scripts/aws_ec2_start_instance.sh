#!/bin/bash

function aws_ec2_start_instance() {
    # 停止中のEC2インスタンスのInstanceId、Nameタグ、Public IPを取得
    instances=$(aws ec2 describe-instances \
        --query 'Reservations[*].Instances[*].[InstanceId,Tags[?Key==`Name`].Value | [0],PublicIpAddress,State.Name]' \
        --filters 'Name=instance-state-name,Values=stopped' \
        --output text)

    # fzf用リストを作成: InstanceId\tName
    fzf_list=$(echo "$instances" | awk -v OFS='\t' '{print $1, $2}')

    # fzfでインスタンスを選択（InstanceIdとNameのみ表示）
    selected=$(echo "$fzf_list" | fzf \
        --header="InstanceId / Name" \
        --prompt="起動するEC2インスタンスを選択してください。 > " \
        --height=50% --layout=reverse --border --preview-window 'right:50%' \
        --with-nth=1,2)

    # 選択されなかった場合は終了
    [ -z "$selected" ] && echo "インスタンスが選択されませんでした。" && return

    # InstanceIdを抽出
    instance_id=$(echo "$selected" | awk '{print $1}')

    echo "$instance_id を起動中..."
    echo ""

    # インスタンスを起動し、起動完了まで待機、その後情報を表示
    aws ec2 start-instances --instance-ids "$instance_id" \
        && aws ec2 wait instance-running --instance-ids "$instance_id" \
        && aws ec2 describe-instances --instance-ids "$instance_id" \
        --query 'Reservations[0].Instances[0].[InstanceId,Tags[?Key==`Name`].Value | [0],State.Name,PrivateIpAddress,PublicIpAddress]' \
        --output json | jq -r '["InstanceId", "Name", "State", "PrivateIp", "PublicIp"], ["----------", "----", "-----", "---------", "--------"], (map(. // "")) | @tsv' | column -t
}

# 実行中のEC2インスタンスをfzfで選び、SSMセッションを開始する
# 引数(--region, --profile など)はdescribe-instancesとstart-sessionの両方に渡す
function aws_ssm_start_session() {
    local instances
    instances=$(aws ec2 describe-instances "$@" \
        --filters 'Name=instance-state-name,Values=running' \
        --query 'Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`].Value | [0],PrivateIpAddress]' \
        --output json | jq -r '.[] | map(. // "-") | @tsv') || return

    if [ -z "$instances" ]; then
        echo "実行中のインスタンスがありません。"
        return 1
    fi

    local selected
    selected=$(printf '%s\n' "$instances" | column -t -s $'\t' | fzf \
        --header="InstanceId / Name / PrivateIp" \
        --prompt="SSMで接続するインスタンスを選択してください。 > " \
        --height=50% --layout=reverse --border)

    [ -z "$selected" ] && echo "インスタンスが選択されませんでした。" && return

    local instance_id
    instance_id=$(awk '{print $1}' <<< "$selected")

    echo "$instance_id に接続します..."
    aws ssm start-session "$@" --target "$instance_id"
}
