

class PageViewItem {
  String imagePath;
  String title;
  String subTitle;
  PageViewItem(
      {required this.imagePath, required this.title, required this.subTitle});
}

List<PageViewItem> get pageViewItems {
  List<PageViewItem> items = [];
  items.add(PageViewItem(
      imagePath: 'assets/images/finance.png',
      title: 'دسترسی راحت بـه اطلاعات بازار کریپتو',
      subTitle:
          "با کریپتو بازار میتونی راحت از اطلاعات بازار باخبر بشی و عشق کنی... حالا چجوری؟ بیا صفحه بعدی"));
  items.add(PageViewItem(
    imagePath: 'assets/images/research.png',
    title: "سرچ سریع و آسون در میان صدها رمزارز",
    subTitle:
        'آسون تر از اون چیزی که فکرشو بکنی میتونی بین صدها رمزارز               سرچ کنی',
  ));
  items.add(PageViewItem(
    imagePath: 'assets/images/data-analysis.png',
    title: 'آپدیت و دقیق بودن اطلاعات رمزارزها',
    subTitle:
        'فقط با یک بار پایین کشیدن صفحه میتونی صفحه رو آپدیت بکنی و از اطلاعات دقیق استفاده کنی',
  ));

  return items;
}
