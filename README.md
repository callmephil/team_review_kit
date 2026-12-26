# team_review_kit

Lets the people who test a Flutter app comment on an element, an area or the
whole screen, and answer each other live, on the running app. Each comment says
where its place is in the app and in its code. The package knows no backend:
the app supplies the person, the comments and the actions.

```dart
MaterialApp(
  builder: (context, child) => CommentsOverlay(
    person: signedInPerson, // null hides the tool
    backend: myBackend, // implements CommentsBackend, the same object each time
    currentScreen: () => router.currentPath,
    isEnabled: isTestBuild, // false leaves the app alone
    appVersion: '1.4.0 (12)', // shown on each comment
    device: 'iPhone 17',
    colors: myColors, // the app's theme; null uses the tool's own
    child: child!,
  ),
);
```

Create the overlay in the app's own `lib/`. The folder of the file that
creates it is taken as the project, so widgets written in Flutter, in a package
or in a package kept inside the project are skipped, up to the nearest one the
app wrote.

## What the app must see to

- **`person`**: pass null while a setting turns the tool off. Pass the new
  nickname once it is stored. The tool shows it at once by itself. A new `id`
  starts over: everything open closes.
- **`backend`**: keep one object. Another one starts the live updates over, and
  keeps what is being written.
- **`currentScreen`**: it is asked after each frame, so it must be cheap.
- **`colors`**: build a `CommentsColors` from the app's theme in the same
  `builder`, so it changes with light and dark.
- **`watch()`**: send every comment again after each change, with replies
  oldest first and with everyone's nickname as it is now. Leave `updatedAt`
  null until an edit. An error or the end of the stream shows "Live updates
  stopped" and a **Retry**, which calls `watch()` again.
- **Actions**: `add` and `reply` can come again with the same id after a
  failure, and must then keep one copy. Throw when nothing was stored, and give up after a while when
  there is no connection. The tool shows the failure, but not its reason, so
  report that yourself.
- **Limits**: a comment or reply holds up to 4,000 characters and a nickname
  up to 40 (`CommentLimits`).

A comment that was sent again with other words arrives as `add` and then
`edit`, as the first try may have been stored.

On Android, the system's back button still belongs to the app, also while the
panel is open.

## Without a backend

`package:team_review_kit/testing.dart` has `MemoryComments`: comments several
people share in memory, whose next write can be made to fail.

## What each build knows

| Build | Code line | Name, key, text, position |
| --- | --- | --- |
| Debug | Yes | Yes |
| Profile | Yes | Yes |
| Release | No | Yes. Names are the best guess, and unreadable with `--obfuscate`. |

## Checking it

```sh
flutter test
flutter test --no-track-widget-creation   # as a release build, without code lines
```

In `example/`, this picks a button in a real profile build and prints its
anchor:

```sh
flutter drive --profile -d macos --driver=test_driver/integration_test.dart --target=integration_test/pick_test.dart
```

This takes one comment through everything on a simulator:

```sh
flutter test integration_test/whole_path_test.dart -d <simulator>
```

`example/pictures/` shows the tool in light and dark.
