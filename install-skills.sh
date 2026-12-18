#!/usr/bin/env bash
# Claude Code 스킬을 한 번에 설치한다 (Mac, Linux). 이미 있는 건 건너뛴다.
set -u

failed=()

# $1=이름, $2=소스
add_market() {
  if grep -q "\"name\": \"$1\"" <<<"$markets"; then return; fi
  echo "+ 목록 추가: $1"
  claude plugin marketplace add "$2" </dev/null || { failed+=("$1 목록"); return 1; }
}

# $1=plugin@marketplace
install_plugin() {
  if grep -q "\"id\": \"$1\"" <<<"$plugins"; then echo "· 이미 있음: $1"; return; fi
  echo "+ 설치: $1"
  claude plugin install "$1" --scope user </dev/null || failed+=("$1")
}

# $1=확인할 폴더 이름, 나머지=skills add 인자
install_skill() {
  local dir=$1; shift
  if [ -f "$HOME/.claude/skills/$dir/SKILL.md" ]; then echo "· 이미 있음: $dir"; return; fi
  echo "+ 설치: $dir"
  npx -y skills@latest add "$@" --agent claude-code --global --copy --yes </dev/null
  # skills CLI 는 실패해도 0 을 돌려줄 수 있어 파일로 확인한다.
  [ -f "$HOME/.claude/skills/$dir/SKILL.md" ] || failed+=("$dir")
}

install_graphify() {
  if [ -f "$HOME/.claude/skills/graphify/SKILL.md" ]; then echo "· 이미 있음: graphify"; return; fi
  if ! command -v uv >/dev/null; then
    echo "- 건너뜀: graphify (uv 가 필요해요: https://docs.astral.sh/uv/)"; return
  fi
  echo "+ 설치: graphify"
  uv tool install graphifyy </dev/null && "$(uv tool dir --bin)/graphify" install </dev/null || { failed+=("graphify"); return; }
  uv tool update-shell </dev/null  # 새 터미널에서 graphify 명령을 찾게 한다
}

main() {
  local cmd
  for cmd in claude git npx; do
    command -v "$cmd" >/dev/null || { echo "$cmd 명령이 없어요. README 의 준비물을 먼저 설치해 주세요."; exit 1; }
  done
  plugins=$(claude plugin list --json 2>/dev/null </dev/null)
  markets=$(claude plugin marketplace list --json 2>/dev/null </dev/null)

  add_market claude-plugins-official anthropics/claude-plugins-official && install_plugin mattpocock-skills@claude-plugins-official
  add_market ponytail DietrichGebert/ponytail && install_plugin ponytail@ponytail
  add_market ui-ux-pro-max-skill nextlevelbuilder/ui-ux-pro-max-skill && install_plugin ui-ux-pro-max@ui-ux-pro-max-skill
  add_market marketingskills coreyhaines31/marketingskills && install_plugin marketing-skills@marketingskills
  add_market humanizer blader/humanizer && install_plugin humanizer@humanizer
  add_market im-not-ai epoko77-ai/im-not-ai && install_plugin humanize-korean@im-not-ai

  # hyperframes 의 git-lfs 파일은 시험용 영상뿐이라 받지 않는다 (git-lfs 가 없어도 설치되게).
  GIT_CONFIG_COUNT=3 \
  GIT_CONFIG_KEY_0=filter.lfs.process GIT_CONFIG_VALUE_0= \
  GIT_CONFIG_KEY_1=filter.lfs.smudge GIT_CONFIG_VALUE_1=cat \
  GIT_CONFIG_KEY_2=filter.lfs.required GIT_CONFIG_VALUE_2=false \
  add_market hyperframes https://github.com/heygen-com/hyperframes.git && install_plugin hyperframes@hyperframes

  install_skill interview-me addyosmani/agent-skills --skill interview-me
  install_skill archify https://archify.si --skill archify --skill archify-pr
  install_graphify

  echo
  if [ ${#failed[@]} -gt 0 ]; then
    echo "실패한 항목: ${failed[*]}"
    echo "다시 실행하면 실패한 것만 다시 설치해요."
    exit 1
  fi
  echo "완료! Claude Code 를 껐다 켜면 스킬을 쓸 수 있어요."
}

main
