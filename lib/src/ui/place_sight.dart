/// Whether a person can see a comment's place now.
enum PlaceSight {
  clear,

  /// On the screen, and at least partly under the card or the keyboard.
  covered,

  /// Scrolled away, changed, under a page of the app, or on another screen.
  missing,
}
