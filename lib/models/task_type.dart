enum TaskType {
  trace,
  letterSelection,
  spelling,
  matchingPictures,
  matchingWords,
  fillInBlank,
  arrangeSentence,
  matraExplanation,
  matraPlacement,
}

TaskType taskTypeFromString(String value) {
  return TaskType.values.firstWhere(
        (t) => t.name == value,
    orElse: () => throw ArgumentError('Unknown task type: $value'),
  );
}