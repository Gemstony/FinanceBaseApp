abstract final class InstitutionBrand {
  static const name = String.fromEnvironment(
    'INSTITUTION_NAME',
    defaultValue: 'Your Institution',
  );
}
