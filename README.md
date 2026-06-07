# `create-expo-module@sdk-54` is broken — it crashes, and would scaffold the wrong SDK

Minimal reproducible example for an [expo/expo](https://github.com/expo/expo) CLI bug.

## TL;DR

`npx create-expo-module@sdk-54 my-module` **crashes** with `usesExpoUI is not defined`.
The root cause is that the `@sdk-54` dist-tag of the CLI does **not** scaffold an SDK 54
module: for standalone (non-`--local`) modules it always downloads
`expo-module-template@latest` (currently **SDK 56**) instead of the matching
`@sdk-54` template.

## Reproduce

```bash
./reproduce.sh
# or directly:
npx create-expo-module@sdk-54 my-module
```

## Expected

An Expo **SDK 54** module + example. The matching `@sdk-54` templates exist on npm:
`expo-module-template@sdk-54` = `11.0.19`, `expo-template-blank-typescript@sdk-54` = `54.0.45`.

## Actual

It crashes — full log in [`crash-output.txt`](./crash-output.txt):

```
✖ Creating the module from template files
ReferenceError: ejs:31
 >> 31| <% if (usesExpoUI) { -%>
    32|     "@expo/ui": "^56.0.10",
usesExpoUI is not defined
    at createModuleFromTemplate (.../create-expo-module@1.0.15/.../create-expo-module.js:296:47)
```

The `@sdk-54` CLI (`create-expo-module@1.0.15`) renders `expo-module-template@latest`
(`56.0.13`), which added an EJS variable (`usesExpoUI`) the older CLI doesn't define.
Even without the crash, the generated `package.json` targets **SDK 56**
(`expo ^56`, `react-native 0.82`, `@expo/ui ^56`) despite the `@sdk-54` tag.

## Root cause

For non-local modules the template dist-tag is hardcoded to `latest`:

- `packages/create-expo-module/src/templateUtils.ts` — `getTemplateVersion()`:
  ```ts
  if (!isLocal) {
    return 'latest';
  }
  // only --local derives `sdk-${major}` from the project's expo version
  ```
- `packages/create-expo-module/src/createExampleApp.ts`:
  ```ts
  const templateVersion = env.EXPO_BETA ? 'next' : 'latest';
  const template = `expo-template-blank-typescript@${templateVersion}`;
  ```

Both are still present on `main`.

## Suggested fix

For non-local modules, derive the template dist-tag from the CLI's own published SDK
(mirroring the `--local` path), falling back to `latest`. Apply the same to the
example-app template in `createExampleApp.ts`. Alternatively, accept an npm dist-tag
in `--source` or add an explicit `--sdk <major>` flag.

## Relevant npm dist-tags

| package | `@sdk-54` | `@latest` |
|---|---|---|
| create-expo-module | 1.0.15 | 56.0.3 |
| expo-module-template | 11.0.19 | 56.0.13 |
| expo-template-blank-typescript | 54.0.45 | 56.0.23 |
