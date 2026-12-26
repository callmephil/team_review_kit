/// What a person pointed at.
enum CommentAnchorKind {
  element,
  area,
  screen;

  bool get isElement => this == element;
  bool get isArea => this == area;
  bool get isScreen => this == screen;
}
