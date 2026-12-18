class UIStrings {
  UIStrings._();

  // Common Actions
  static const backToJourney = 'Back to Journey';
  static const continueLabel = 'Continue';
  static const startLabel = 'START';
  static const continueCapsLabel = 'CONTINUE';
  static const cancel = 'Cancel';
  static const confirm = 'Confirm';
  static const discard = 'Discard';
  static const ok = 'OK';
  static const close = 'Close';
  static const copy = 'Copy';
  static const playAgainLabel = 'Play Again';

  // Splash Screen
  static const appNameCaps = 'GURMUKHI SIKHO';
  static const appNameGurmukhi = 'ਗੁਰਮੁਖੀ ਸਿੱਖੋ';
  static const byGNPS = 'BY GNPS';

  // Common Labels
  static const taskLabel = 'Task';
  static const ofLabel = 'of';
  static const scoreLabel = 'Score';
  static const bestLabel = 'Best';
  static const loading = 'Loading...';

  // Support
  static const supportEmail = 'support@gnps.nsw.edu.au';
  static const contactSupport = 'Contact Support';

  // Profile
  static const profileTitle = 'Profile';
  static const addNameHint = 'Add your name';
  static const yourNameLabel = 'Your name';
  // Streak
  static const streakTitle = 'Streak';
  static String streakDays(int n) => '$n day${n == 1 ? '' : 's'}';
  static String lessonsCompleted(int n) => 'Lessons completed: $n';
  static const greeting = 'Sat Sri Akal 🙏';

  // Achievements
  static const achievementsTitle = 'Achievements';
  static const trophyBronze = 'Bronze';
  static const trophySilver = 'Silver';
  static const trophyGold = 'Gold';
  static const trophyMaster = 'Crossword Master';
  static const easy = 'Easy';
  static const medium = 'Medium';
  static const hard = 'Hard';
  
  static const gameHighScores = 'Game High Scores';
  static String trophyUnlocked(String tier) => '$tier Trophy Unlocked!';
  static String masterEarned(String name) => '$name Unlocked!';
  static String forGame(String title) => 'for $title';
  static String bestAttempt(int score) => 'Best: $score ⭐';
  static const noTrophiesMessage =
      'No games unlocked yet! Finish your first few lessons on the map to see your achievements here.';

  // Settings
  static const settingsTitle = 'Settings';
  static const soundLabel = 'Sound';
  static const hapticsLabel = 'Haptic feedback';
  static const themeColorLabel = 'Theme color';
  static const aboutLabel = 'About';
  static const appVersionLabel = 'App version';
  static const contentVersionLabel = 'Lesson content version';
  static const totalLessonsLabel = 'Total lessons';
  static const totalTasksLabel = 'Total interactive tasks';
  static const totalGamesLabel = 'Total games';
  static const artworkAttributionsLabel = 'Artwork Attributions';
  static const accountManagementLabel = 'Account management';
  static const factoryResetLabel = 'Factory Reset';
  static const debugToolsLabel = 'Debug Tools';
  static const markAllCompleteLabel = 'Mark All Lessons Complete';
  static const contentDebugLabel = 'Content Review Tools';
  static const crosswordDebugLabel = 'Crossword Layout Review';
  static const tracingRecorderLabel = 'Tracing Checkpoint Recorder';
  static const testCelebrationLabel = 'Test Achievement Celebration';
  static const disableDevModeLabel = 'Disable Developer Mode';

  // Dialogs & Snackbars
  static const factoryResetTitle = 'Factory Reset?';
  static const factoryResetWarning =
      "This clears all points, streaks, and lesson progress, and reloads lesson content fresh. This can't be undone.";
  static const resetEverything = 'Reset Everything';
  static const discardChangesTitle = 'Discard changes?';
  static const discardChangesContent = "You haven't saved your new look yet.";
  static const keepEditing = 'Keep editing';
  static const noHeartsTitle = 'No Hearts! ❤️';
  static const noHeartsContent =
      'You need at least one heart to play this game. Visit the shop to get more!';
  static const goToShop = 'Go to Shop';
  static const unlockDevModeTitle = 'Unlock Developer Mode';
  static const enterSecretCode = 'Enter secret code';
  static const unlock = 'Unlock';
  static const devModeUnlocked = 'Developer mode unlocked!';
  static const incorrectCode = 'Incorrect code.';
  static const copiedToClipboard = 'Copied to clipboard';
  static String devModeSteps(int n) =>
      'You are $n step${n == 1 ? '' : 's'} away from developer mode.';

  // Games
  static const selectDifficulty = 'Select difficulty:';
  static const listenToLetter = 'Listen to the letter:';
  static const listenToWord = 'Listen to the word:';
  static const hints = 'Hints';
  static const victoryTitle = 'VICTORY!';
  static const gameOverTitle = 'GAME OVER';
  static String finalScore(int n) => 'Final Score: $n';

  // Onboarding
  static const introTagline =
      'Learn Punjabi through short lessons — earn gems, build streaks, '
      'unlock and play word games and customize your own avatar along the way.';
  static const getStarted = 'Get started';

  // Goal Setup
  static const goalTitle = 'Set your daily goal';
  static const goalQuestion =
      'How much time do you want to spend learning each day?';
  static const goalCasual = 'Casual';
  static const goalRegular = 'Regular';
  static const goalSerious = 'Serious';
  static const goalIntense = 'Intense';
  static String goalMinutesPerDay(int minutes) => '$minutes min/day';

  // Avatar Selection
  static const chooseAvatarTitle = 'Choose your avatar';
  static const callYouPrompt = 'What should we call you?';
  static const pickAvatarPrompt = "Pick who'll join you on this journey";

  // Avatar Customization
  static const customizeAvatarTitle = 'Customize Avatar';
  static const noOwnedItems = 'No owned items in this category yet.';

  // Achievements (additional)
  static const totalAchievementsLabel = 'TOTAL ACHIEVEMENTS';
  static String achievementsEarned(int n) => '$n Earned';
  static String crosswordProgress(int done, int total) =>
      'Progress: $done / $total Levels';

  // Shop
  static const shopTitle = 'Shop';
  static const shopFilterAll = 'All';
  static const shopFilterPowerUps = 'Power-ups';
  static const shopLoadError = 'Could not load shop.';
  static const noShopItems = 'No items found.';
  static String purchaseSuccess(String name) => 'You bought $name!';
  static String purchaseInsufficient(String currency) =>
      'Not enough $currency yet.';
  static String purchaseAlreadyOwned(String name) => 'You already own $name.';

  // Navigation & Journey
  static const journeyLabel = 'Journey';
  static const celebrationBarrierLabel = 'Celebration';

  // Splash
  static const checkingForUpdates = 'Checking for updates…';
  static String installingContent(Object version) =>
      'Installing new content (v$version)…';
  static const readyLabel = 'Ready!';

  // Lesson
  static String sectionComplete(String title) => '$title Complete! 🏆';
  static String sectionCompleteMessage(int points, String currency) =>
      'Great job! You earned $points $currency. Ready for the next chapter?';
  static const lessonCompleteTitle = 'Lesson complete! 🎉';
  static String lessonCompleteMessage(int points, String currency) =>
      'You earned $points $currency';
  static const noTasksMessage = 'No tasks in this lesson';
  static const correctLabel = 'Correct!';

  // Streak
  static const monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const streakLoadError = 'Could not load streak data.';
  static const dayStreakLabel = 'day streak';

  // Settings
  static const supportRequestSubject = 'Support Request: Gurmukhi Sikho';

  // Attributions
  static const attrCharacterAvatars = 'Character Avatars';
  static const attrBoyGirlAvatars = 'Boy and Girl Avatars';
  static const attrIndianVectors = 'Indian Vectors by Vecteezy';
  static const attrVecteezyUrl = 'https://www.vecteezy.com/free-vector/indian';
  static const attrShopItems = 'Shop Items';
  static const attrTurbans = 'Turbans and Traditional Clothing';
  static const attrAccessories = 'Accessories';
  static const attrOriginalArtwork = 'Original artwork by GNPS Team.';
  static const attrAppIcons = 'Application Icons';
  static const attrMaterialIcons = 'Material Icons';
  static const attrMaterialLicense = 'Google Material Design (Apache License 2.0).';
  static const attrThanks =
      'Thank you to all the artists who contributed to this project.';

  // Errors
  static String errorLoadingCatalog(Object e) => 'Error loading catalog: $e';
  static String errorLoadingProgress(Object e) => 'Error loading progress: $e';
  static String errorLoadingLessons(Object e) => 'Error loading lessons: $e';
  static String errorLoadingProfile(Object e) => 'Error loading profile: $e';
  static String errorLoadingJourney(Object e) => 'Error loading journey: $e';
  static String errorLoadingAvatars(Object e) => 'Error loading avatars: $e';
  static String errorLoadingSettings(Object e) => 'Error loading settings: $e';

  // Task Widgets
  static const dragItemsHere = 'Drag items here';
  static const dragWordsHere = 'Drag words here in order';
  static const dragLettersHere = 'Drag letters here';
  static const hearPronunciation = 'Hear pronunciation';
  static const doneLabel = 'Done';
  static const clearLabel = 'Clear';
  static const checkLabel = 'Check';
  static const nextLabel = 'Next';
  static const gotItLabel = 'Got it';
  static const hintLabel = 'Hint';
  static const blankPlaceholder = '___';
  static const traceInstruction = 'Trace the letter';
  static const letterSelectionInstruction = 'Listen and select the correct letter';
  static const vowelSoundSelectionInstruction = 'Listen and select the correct sound';
  static const spellingInstruction = 'Spell the word';
  static const matchingPicturesInstruction = 'Select the correct picture';
  static const matchingWordsInstruction = 'Match Gurmukhi words to English';
  static const fillInBlankInstruction = 'Fill in the blank';
  static const arrangeSentenceInstruction = 'Arrange the sentence';
  static const matraPlacementInstruction =
      'Drag the vowel sign onto the right letter';
  static const matraPlacementHint =
      'Drag a sign onto a letter (or tap to select)';
  static const traceOffLetter = 'Off the letter — tap Clear and try again';
  static const traceNicelyDone = 'Nicely traced! Tap Done.';
  static String traceKeepTracing(int percent) =>
      'Keep tracing the whole letter ($percent%)';

  // Game UI
  static String scoreLine(int score) => '$scoreLabel: $score';
  static String difficultyLine(String name) => 'Difficulty: $name';
  static String levelProgress(int current, int total) => 'Level $current / $total';
  static const allLevelsCompleteTitle = 'Congratulations! 🎉';
  static const allLevelsCompleteBody = 'You finished all levels!';
  static const ownedLabel = 'Owned';
  static String ownedCount(int n) => 'Owned: $n';
}
