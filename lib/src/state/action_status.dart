enum ActionStatus {
  idle,
  pending,
  failed;

  bool get isIdle => this == idle;
  bool get isPending => this == pending;
  bool get isFailed => this == failed;
}
