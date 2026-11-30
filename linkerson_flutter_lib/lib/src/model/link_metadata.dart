class LinkMetadata {
  const LinkMetadata({
    this.ogTitle,
    this.ogDescription,
    this.ogImage,
  });

  final String? ogTitle;
  final String? ogDescription;
  final String? ogImage;

  Map<String, dynamic> toJson() => {
    if (ogTitle != null) 'og_title': ogTitle,
    if (ogDescription != null) 'og_description': ogDescription,
    if (ogImage != null) 'og_image': ogImage,
  };
}
