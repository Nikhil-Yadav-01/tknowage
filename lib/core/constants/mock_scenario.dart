/// Scenarios for simulating network and edge case states during development and preview.
enum MockScenario {
  /// Always succeeds with the full data catalog.
  normal,

  /// Simulates realistic conditions: 900ms delay, ~25% error, ~15% empty, ~60% success.
  randomSimulation,

  /// Always throws a simulated network error.
  forceError,

  /// Always returns an empty feed/data model.
  forceEmpty,
}
