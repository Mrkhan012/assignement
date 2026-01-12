class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Medicine Reminder';

  // Home Screen
  static const String homeTitle = 'My Medicines';
  static const String emptyListTitle = 'No Medicines Added';
  static const String emptyListSubtitle =
      'Tap the + button to add your first medicine reminder';

  // Add Medicine Screen
  static const String addMedicine = 'Add Medicine';
  static const String editMedicine = 'Edit Medicine';
  static const String medicineName = 'Medicine Name';
  static const String medicineNameHint = 'Enter medicine name';
  static const String dosage = 'Dosage';
  static const String dosageHint = 'e.g., 1 tablet, 5ml';
  static const String scheduleTime = 'Schedule Time';
  static const String selectTime = 'Select Time';
  static const String notes = 'Notes (Optional)';
  static const String notesHint = 'Any additional instructions';
  static const String save = 'Save Medicine';
  static const String update = 'Update Medicine';
  static const String cancel = 'Cancel';

  // Validation
  static const String nameRequired = 'Please enter medicine name';
  static const String dosageRequired = 'Please enter dosage';
  static const String timeRequired = 'Please select a time';

  // Notifications
  static const String notificationTitle = 'Medicine Reminder';
  static const String notificationBody = "Time to take your medicine: ";

  // Actions
  static const String delete = 'Delete';
  static const String deleteConfirmTitle = 'Delete Medicine';
  static const String deleteConfirmMessage =
      'Are you sure you want to delete this medicine reminder?';

  // Time
  static const String today = 'Today';
  static const String morning = 'Morning';
  static const String afternoon = 'Afternoon';
  static const String evening = 'Evening';
  static const String night = 'Night';
}
