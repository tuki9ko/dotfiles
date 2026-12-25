# ヒストリ表示
function history-all { history -E 1 }

# MSYS2 使ってた時の名残
function wincmd(){
	CMD=$1
	shift
	$CMD $* 2>&1 | iconv -f CP932 -t UTF-8
}

# ソースコード中に書かれたSQLを抽出する
# クリップボードで渡された文字列の中で '"' で囲まれた文字を抽出してクリップボードに上書きする
function sqlext(){
	cout | sed -e 's/[^"]*"\([^"]*\)".*/\1/' | cin && cout;
}

# peco でグラフィカルに cd 
function lscd(){
	if [ `which peco` ] ; then
		local dir="$( find . -maxdepth 1 -type d | sed -e 's;\./;;' | peco )"
		if [ ! -z "$dir" ] ; then
			cd "$dir"
			lscd
		fi
	fi
}

# cd file で file のあるディレクトリに移動
function cd(){
	if [[ -e $1 && ! -d $1 ]]; then
		builtin cd -- "$(dirname -- "$1")"
	else
		builtin cd "$@"
	fi

	local ret=$?
	if [[ ($ret -eq 0) && (${#FUNCNAME[*]} -eq 1) ]]; then
		history -s cd $(printf "%q" "$PWD")
	fi
	return $ret
}

# crontab -r を封印
function crontab(){
	local opt
	for opt in "$@"; do
		if [[ $opt == -r ]]; then
			echo 'crontab -r is sealed!'
			return 1
		fi
	done
	command crontab "$@"
}

# ファイル,ディレクトリ,コマンドなどの存在チェック
function exist(){
	return `type $1 > /dev/null 2>&1`
}

# プラべ用のアカウントで git init(グローバルは仕事用)
function git-formal-init(){
	git init
	git config --local user.name "tuki9ko"
	git config --local user.email "arkmisha@gmail.com"
}

# プラべ用のアカウントで過去改変
function fix-formal-committer(){
	echo '@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@'
	echo '@    WARNING: THIS COMMAND REWRITES HISTORY!!    @'
	echo '@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@'
	echo 'Are you sure you want to continue executing [y/N]? >'
	
	read answer
	answer=`printf $answer | grep -iE '^(yes|y|no|n)$' | tr "[:lower:]" "[:upper:]"`

	case "$answer" in
		"Y" | "YES" )
			git filter-branch -f --env-filter "GIT_AUTHOR_NAME='tuki9ko'; GIT_AUTHOR_EMAIL='arkmisha@gmail.com'; GIT_COMMITTER_NAME='tuki9ko'; GIT_COMMITTER_EMAIL='arkmisha@gmail.com';" HEAD
			echo 'Done. If you use remote branch, please execute `git push -f ...` .'
			;;
		"*" )
			echo 'Aborted'
			;;
	esac
}

function git(){
	if [[ `pwd -P` =~ ^/mnt/[a-zA-Z]/?.*$ ]]; then
		noglob /mnt/c/Program\ Files/Git/bin/git.exe "$@"
	else
		noglob /usr/bin/git "$@"
	fi
}

function ecs-execute-command() {
  ECS_CLUSTER=$1
  ECS_CONTAINER=$2
  ECS_COMMAND=$3
  ECS_TASK=$(AWS_PROFILE=$AWS_PROFILE aws ecs list-tasks --cluster $ECS_CLUSTER | jq -r ".taskArns[0]" | sed -r 's/.+\/(.+)/\1/')
  aws ecs execute-command \
    --cluster $ECS_CLUSTER \
    --task $ECS_TASK \
    --container $ECS_CONTAINER \
    --interactive \
    --command $ECS_COMMAND
}

alias ecs-exec='ecs-execute-command'

function __ecs-select() {
  local prompt=$1
  if (( $+commands[fzf] )); then
    fzf --height='~40%' --layout=reverse --prompt="${prompt}> "
  else
    local -a lines
    lines=("${(@f)$(cat)}")
    local choice
    local PS3="${prompt}> "
    select choice in "${lines[@]}"; do
      [[ -n "$choice" ]] && { echo "$choice"; break }
    done < /dev/tty
  fi
}

function ecs-execute-command2() {
  local cluster=$1

  # クラスタ未指定なら一覧から選択
  if [[ -z "$cluster" ]]; then
    cluster=$(aws ecs list-clusters | jq -r '.clusterArns[]' | sed 's|.*/||' | __ecs-select Cluster)
    [[ -z "$cluster" ]] && return 1
  fi
  echo "Cluster: $cluster"

  local task_arns
  task_arns=$(aws ecs list-tasks --cluster "$cluster" --desired-status RUNNING) || return 1
  task_arns=$(echo "$task_arns" | jq -r '.taskArns[]')
  if [[ -z "$task_arns" ]]; then
    echo "no running tasks in cluster: $cluster" >&2
    return 1
  fi

  # タスク一覧(ID / タスク定義 / 状態 / 起動時刻 / グループ)から選択
  local task
  task=$(aws ecs describe-tasks --cluster "$cluster" --tasks ${=task_arns} \
    | jq -r '.tasks[] | [(.taskArn | split("/") | last), (.taskDefinitionArn | split("/") | last), .lastStatus, (.startedAt // "-"), .group] | @tsv' \
    | column -t -s $'\t' \
    | __ecs-select Task \
    | awk '{print $1}')
  [[ -z "$task" ]] && return 1
  echo "Task: $task"

  # 選択したタスク内のコンテナから選択
  local container
  container=$(aws ecs describe-tasks --cluster "$cluster" --tasks "$task" \
    | jq -r '.tasks[0].containers[] | [.name, .lastStatus, (.healthStatus // "-")] | @tsv' \
    | column -t -s $'\t' \
    | __ecs-select Container \
    | awk '{print $1}')
  [[ -z "$container" ]] && return 1
  echo "Container $container"

  # コンテナ選択後にコマンドを入力(空なら /bin/bash)
  # コンテナ内にコマンドが存在せず起動に失敗した場合はコマンド入力からやり直す
  # (execute-command は失敗しても終了コードが 0 のことがあるため出力で判定する)
  local cmd session_log
  session_log=$(mktemp)
  while true; do
    read "cmd?command [/bin/bash]: "
    cmd=${cmd:-/bin/bash}

    aws ecs execute-command \
      --cluster "$cluster" \
      --task "$task" \
      --container "$container" \
      --interactive \
      --command "$cmd" 2>&1 | tee "$session_log"

    if grep -qE 'Unable to start command|executable file not found' "$session_log"; then
      echo "failed to start command in container: $cmd" >&2
      continue
    fi
    break
  done
  rm -f "$session_log"
}

alias ecs-exec2='ecs-execute-command2'

