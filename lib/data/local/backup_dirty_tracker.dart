/// Tracks which local data collections have changed since the last cloud backup.
///
/// Used by [DatabaseService] to mark boxes dirty and by the backup scheduler
/// to decide what needs uploading.
class BackupDirtyTracker {
  BackupDirtyTracker._();
  static final BackupDirtyTracker instance = BackupDirtyTracker._();

  final Set<String> _dirtyBoxes = <String>{};
  bool _settingsDirty = false;
  bool _paused = false;

  bool get isPaused => _paused;

  void pause() => _paused = true;

  void resume() => _paused = false;

  void markDirty(String boxName) {
    if (_paused) return;
    _dirtyBoxes.add(boxName);
  }

  void markSettingsDirty() {
    if (_paused) return;
    _settingsDirty = true;
  }

  Set<String> get dirtyBoxes => Set.unmodifiable(_dirtyBoxes);

  bool get isSettingsDirty => _settingsDirty;

  bool get hasDirtyData => _dirtyBoxes.isNotEmpty || _settingsDirty;

  void clearBox(String boxName) => _dirtyBoxes.remove(boxName);

  void clearSettings() => _settingsDirty = false;

  void clearAll() {
    _dirtyBoxes.clear();
    _settingsDirty = false;
  }
}
