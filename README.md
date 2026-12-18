# Claude Code 스킬 모음 설치

자주 쓰는 Claude Code 스킬을 명령 한 줄로 설치해요. 이미 있는 스킬은 건너뛰니 여러 번 실행해도 괜찮아요.

## 준비물

- [Claude Code](https://code.claude.com/docs/en/setup)
- [Node.js](https://nodejs.org/ko) (LTS)
- [Git](https://git-scm.com/downloads)
- [uv](https://docs.astral.sh/uv/getting-started/installation/) (선택: graphify 를 쓸 때만. 없으면 graphify 만 빼고 설치돼요)

## 설치

**Mac** — 터미널에 붙여 넣기

```bash
curl -fsSL https://raw.githubusercontent.com/rlaals0625-source/claude-skills-installer/main/install-skills.sh | bash
```

**Windows** — PowerShell 에 붙여 넣기

```powershell
irm https://raw.githubusercontent.com/rlaals0625-source/claude-skills-installer/main/install-skills.ps1 | iex
```

끝나면 Claude Code 를 껐다 켜 주세요.

## 설치되는 스킬

| 스킬 | 하는 일 | 만든 곳 |
|---|---|---|
| interview-me | 요청이 모호할 때 하나씩 질문해서 진짜 의도를 찾아요 | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| Matt Pocock Skills | Grill Me, TDD, 버그 진단 같은 개발 스킬 모음 | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) |
| Ponytail | 가장 작고 단순한 코드로 문제를 풀어요 | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| UI UX Pro Max | 화면 디자인, 디자인 시스템, 배너, 슬라이드 | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) |
| Marketing Skills | 카피라이팅, SEO, 광고, 이메일 | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) |
| Humanizer | 영어 글에서 AI 티를 지워요 | [blader/humanizer](https://github.com/blader/humanizer) |
| Humanize Korean | 한국어 글에서 번역투 같은 AI 티를 지워요 | [epoko77-ai/im-not-ai](https://github.com/epoko77-ai/im-not-ai) |
| HyperFrames | HTML 로 영상을 만들고 편집해요 | [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) |
| Archify | 구조도, 흐름도를 HTML 로 그려요 | [tt-a1i/archify](https://github.com/tt-a1i/archify) |
| graphify | 코드와 문서를 지식 그래프로 만들어요. 설치할 때 `~/.claude/CLAUDE.md` 에 안내 몇 줄을 더해요 | [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) |

이 저장소에는 설치 스크립트만 있어요. 스킬은 각 만든 곳에서 바로 받고, 저작권과 라이선스도 각 만든 곳을 따라요.

## 끄거나 지우기

- 플러그인: Claude Code 에서 `/plugin`
- interview-me, archify: `~/.claude/skills` 에서 해당 폴더 삭제
- graphify: `graphify uninstall`
