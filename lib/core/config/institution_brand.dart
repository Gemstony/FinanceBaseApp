abstract final class InstitutionBrand {
  static const name = String.fromEnvironment(
    'INSTITUTION_NAME',
    defaultValue: 'Your Institution',
  );

  static const logoAssetPath = 'assets/images/site_logo.png';
}
