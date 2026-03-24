# lm-evaluation-harness-en Maintenance

`lm-evaluation-harness-en/` is tracked in this repository as a vendored copy of
[EleutherAI/lm-evaluation-harness](https://github.com/EleutherAI/lm-evaluation-harness),
not as a submodule.

## Current baseline

- Vendor path: `lm-evaluation-harness-en/`
- Upstream repository: `https://github.com/EleutherAI/lm-evaluation-harness`
- Tracking branch: `main`
- Upstream baseline commit: `ee7e8f4fe58e13d6760c066474f0d01477317d1d`
- Vendor sync commit in this repo: `e6ae2af` (`vendor: sync lm-evaluation-harness-en to upstream ee7e8f4`)

The authoritative metadata lives in `vendor/lm-evaluation-harness-en.env`.

## Current local customization layer

The current sync intentionally keeps the runtime code close to upstream `main` and
reintroduces only the Swallow-specific task definitions that are still used by
this repository:

- `lm-evaluation-harness-en/lm_eval/tasks/math_500/`
- `lm-evaluation-harness-en/lm_eval/tasks/gpqa/cot_zeroshot/gpqa_main_cot_zeroshot_meta_llama3_wo_chat.yaml`
- `lm-evaluation-harness-en/lm_eval/tasks/gpqa/cot_zeroshot/_gpqa_cot_zero_shot_meta_llama3_wo_chat_yaml`
- `lm-evaluation-harness-en/lm_eval/tasks/gpqa/cot_zeroshot/utils_wo_chat.py`

## Why manage it this way

The current repository already contains local commits directly on top of the
vendored directory. Replacing it with a submodule or rewriting it into a git
subtree would be a larger migration and would make ongoing work riskier.

Instead, this repository now treats `e6ae2af` as the vendor baseline and manages
anything after that as the customization layer.

This gives two immediate benefits:

- You can always list the customization commits since the current upstream-main sync.
- You can export the customizations as a patch series before attempting the next
  upstream sync.

## Audit current customizations

From the repository root:

```bash
bash scripts/lm_eval_en_vendor.sh summary
bash scripts/lm_eval_en_vendor.sh custom-commits
bash scripts/lm_eval_en_vendor.sh custom-files
bash scripts/lm_eval_en_vendor.sh diffstat
```

To export the patch stack:

```bash
bash scripts/lm_eval_en_vendor.sh export-patches /tmp/lm_eval_en_patches
```

## Recommended update workflow

When you want to follow upstream `main`, use a dedicated sync branch and keep the
vendor refresh commit separate from your local customizations.

1. Create a sync branch.

```bash
git switch -c sync/lm-eval-en-$(date +%Y%m%d)
```

2. Export the current customization patch stack.

```bash
bash scripts/lm_eval_en_vendor.sh export-patches /tmp/lm_eval_en_patches
```

3. Fetch the upstream repository in a temporary clone or remote.

Example with a temporary clone:

```bash
git clone --depth 1 --branch main https://github.com/EleutherAI/lm-evaluation-harness /tmp/lm-evaluation-harness-upstream
```

4. Replace `lm-evaluation-harness-en/` with the upstream snapshot and commit that
   refresh by itself.

Suggested commit message:

```text
vendor: sync lm-evaluation-harness-en to upstream <upstream-sha>
```

5. Reapply only the patches that are still needed.

Two safe options:

- Cherry-pick the relevant historical commits touching `lm-evaluation-harness-en/`
- Apply the exported patch series on top of the vendor sync commit

6. Resolve conflicts, run validation, and commit the surviving customization
   patches separately from the vendor sync commit.

This separation matters. If the vendor refresh and the local changes are mixed
into one commit, it becomes hard to answer either of these questions:

- What changed because upstream changed?
- What changed because Swallow customized the harness?

## Commit discipline for future changes

For new customization work under `lm-evaluation-harness-en/`, prefer one of these
prefixes in the commit subject:

- `vendor:` for pure upstream refreshes
- `harness-en:` for local customizations
- `harness-en(task):` for task-specific local changes

Examples:

- `vendor: sync lm-evaluation-harness-en to upstream 1234abcd`
- `harness-en: adjust vllm stop token handling`
- `harness-en(math_500): update extraction fallback`

This makes `git log -- lm-evaluation-harness-en` much easier to read.

## Optional next step

If you later want stricter separation, the next migration step should be to keep
an `upstream/lm-eval-en` branch that mirrors upstream snapshots only, then
reapply local customization commits onto a working branch. That is a reasonable
future improvement, but the audit script and metadata file added here already
solve the immediate visibility problem without rewriting history.
