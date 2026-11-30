import 'package:flutter/material.dart';

import 'teacher_list_screen.dart';

class MainMenu extends StatefulWidget {
  final String firstname;
  final String lastname;
  const MainMenu({super.key, this.firstname = '', this.lastname = ''});
  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  static const Color green = Color(0xFF13833B);
  static const Color darkGreen = Color(0xFF075B2B);

  static const Color purple = Color(0xFF6414B5);
  static const Color pageBackground = Color(0xFFF7F7FC);
  final List<_HomeMenu> _mainMenus = const [
    _HomeMenu(
      'ข้อมูลอาจารย์',
      'images/teacher.jpg',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),
    _HomeMenu(
      'ข้อมูลนักศึกษา',
      'images/student.jpg',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),
    _HomeMenu(
      'ฝึกประสบการณ์',
      'images/company.png',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),
    _HomeMenu(
      'เตรียมฝึกประสบการณ์',
      'images/company.png',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),
  ];
  final List<_HomeMenu> _activityMenus = const [
    _HomeMenu(
      'กิจกรรม\nโปรแกรม',
      'images/csitlogo.png',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),

    _HomeMenu(
      'กิจกรรม\nคณะ',
      'images/digit.png',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),
    _HomeMenu(
      'กิจกรรม\nมหาวิทยาลัย',
      'images/crrulogo.png',
      Color(0xFFB9E1FF),
      Color(0xFF1674C5),
    ),
  ];
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openMenu(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('เมนู$title (กําลังรอเชื่อมต่อหน้าจอและ API)'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openTeacherList() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TeacherListScreen()),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
    if (index != 0) {
      const tabs = ['หน้าหลัก', 'ข่าวสาร', 'กิจกรรม', 'บัญชีผู้ใช้'];
      _openMenu(tabs[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildGreenHeader()),
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildBanner()),
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                icon: Icons.grid_view_rounded,
                title: 'ข้อมูลหลัก',
                onSeeAll: () => _openMenu('ข้อมูลทั้งหมด'),
              ),
            ),
            SliverToBoxAdapter(child: _buildMainMenuGrid()),
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                icon: Icons.campaign_rounded,
                title: 'ข่าวประชาสัมพันธ์',
                onSeeAll: () => _openMenu('ข่าวประชาสัมพันธ์ทั้งหมด'),
              ),
            ),
            SliverToBoxAdapter(child: _buildNewsCard()),
            SliverToBoxAdapter(
              child: _buildSectionTitle(
                icon: Icons.calendar_month_rounded,
                title: 'กิจกรรม',
                onSeeAll: () => _openMenu('กิจกรรมทั้งหมด'),
              ),
            ),
            SliverToBoxAdapter(child: _buildActivityCards()),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildGreenHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 18, 17),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF24A51D), Color(0xFF08752D), Color(0xFF00612B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(27)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 57,
                height: 57,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white70, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'images/csitlogo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Comsc&It CRRU',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'โปรแกรมวิชาวิทยาการคอมพิวเตอร์และเทคโนโลยีสารสนเทศ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderAction(
                icon: Icons.notifications_none_rounded,
                badge: '3',
                onTap: () => _openMenu('การแจ้งเตือน'),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => _openMenu('บัญชีผู้ใช้'),
                borderRadius: BorderRadius.circular(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Image.asset(
                        'images/user.png',
                        width: 45,
                        height: 45,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.firstname} ${widget.lastname}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            height: 49,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.10),
                  blurRadius: 12,

                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                if (value.trim().isNotEmpty)
                  _openMenu('ค้นหา: ${value.trim()}');
              },
              decoration: InputDecoration(
                hintText: 'ค้นหาอาจารย์ นักศึกษา สถานที่ หรือข่าวสาร...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF929292),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF666666),
                  size: 23,
                ),
                suffixIcon: IconButton(
                  onPressed: () => _openMenu('ตัวกรองการค้นหา'),
                  icon: const Icon(
                    Icons.tune_rounded,
                    color: Color(0xFF555555),
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() => const SizedBox.shrink();

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 7),
      child: Container(
        height: 174,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: purple.withOpacity(.16),
              blurRadius: 15,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ใช้ภาพตัวอย่างอาคารจาก URL; หากไม่มีอินเทอร์เน็ตจะแสดงพื้นหลังไล่สีแทน
            Image.asset('images/csitbg.jpg', fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color.fromARGB(255, 98, 5, 211).withOpacity(.97),
                    const Color.fromARGB(255, 97, 88, 128).withOpacity(.88),
                    Colors.transparent,
                  ],
                  stops: const [0, .54, 1],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(21, 22, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'CSIT Family',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'ระบบบริการสารสนเทศ\n สําหรับอาจารย์และนักศึกษา',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: List.generate(
                      4,
                      (index) => Container(
                        margin: const EdgeInsets.only(right: 7),
                        width: index == 0 ? 13 : 9,
                        height: index == 0 ? 13 : 9,
                        decoration: BoxDecoration(
                          color: index == 0 ? Colors.white : Colors.white54,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 17, 18, 10),
      child: Row(
        children: [
          Icon(icon, color: purple, size: 27),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: Color(0xFF17152C),
              ),
            ),
          ),
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF21134D),
              padding: const EdgeInsets.symmetric(horizontal: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Row(
              children: [
                Text(
                  'ดูทั้งหมด',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                SizedBox(width: 3),

                Icon(Icons.chevron_right_rounded, size: 21, color: purple),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainMenuGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final spacing = 10.0;
          final width = (constraints.maxWidth - spacing * 3) / 4;
          return Row(
            children: [
              for (int i = 0; i < _mainMenus.length; i++) ...[
                SizedBox(
                  width: width,
                  child: _MainMenuTile(
                    data: _mainMenus[i],
                    onTap: () {
                      if (i == 0) {
                        _openTeacherList();
                      } else {
                        _openMenu(_mainMenus[i].title);
                      }
                    },
                  ),
                ),
                if (i != _mainMenus.length - 1) SizedBox(width: spacing),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildNewsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Material(
        color: Colors.white,

        elevation: 2,
        shadowColor: Colors.black12,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openMenu('รายละเอียดข่าวประชาสัมพันธ์'),
          child: SizedBox(
            height: 126,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(20),
                  ),
                  child: SizedBox(
                    width: 116,
                    height: 126,
                    child: Image.asset(
                      'images/wearecsit.jpg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 7, 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE92727),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Text(
                            'ประกาศ',

                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Expanded(
                          child: Text(
                            'รับสมัครนักศึกษาฝึกประสบการณ์\nประจําภาคเรียนที่ 2/2569',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF171717),
                              fontSize: 13,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Row(
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              color: Color(0xFF777777),
                              size: 16,
                            ),
                            SizedBox(width: 5),
                            Text(
                              '10 พ.ย. 2569',
                              style: TextStyle(
                                color: Color(0xFF777777),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF555555),
                    size: 25,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityCards() {
    return SizedBox(
      height: 151,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 17),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _activityMenus.length,
        separatorBuilder: (_, __) => const SizedBox(width: 11),
        itemBuilder: (context, index) {
          final item = _activityMenus[index];
          return SizedBox(
            width: 128,
            child: _ActivityTile(
              data: item,
              onTap: () => _openMenu(item.title.replaceAll('\n', ' ')),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.07),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: NavigationBar(
        height: 73,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          _bottomItem(Icons.home_outlined, Icons.home_rounded, 'หน้าหลัก'),
          _bottomItem(Icons.article_outlined, Icons.article_rounded, 'ข่าวสาร'),
          _bottomItem(
            Icons.favorite_border_rounded,
            Icons.favorite_rounded,
            'กิจกรรม',
          ),
          _bottomItem(
            Icons.person_outline_rounded,
            Icons.person_rounded,
            'บัญชีผู้ใช้',
          ),
        ],
      ),
    );
  }

  NavigationDestination _bottomItem(
    IconData icon,
    IconData selectedIcon,
    String label,
  ) {
    return NavigationDestination(
      icon: Icon(icon, color: const Color(0xFF777777), size: 24),
      selectedIcon: Icon(selectedIcon, color: purple, size: 26),
      label: label,
    );
  }
}

class _HomeMenu {
  const _HomeMenu(this.title, this.image, this.background, this.foreground);
  final String title;
  final String image;
  final Color background;
  final Color foreground;
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap, this.badge});
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        width: 43,
        height: 45,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(child: Icon(icon, color: Colors.white, size: 29)),

            if (badge != null)
              Positioned(
                top: 0,
                right: -1,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MainMenuTile extends StatelessWidget {
  const _MainMenuTile({required this.data, required this.onTap});
  final _HomeMenu data;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: .88,
      child: Material(
        color: data.background,
        borderRadius: BorderRadius.circular(19),

        elevation: 2,
        shadowColor: Colors.black12,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. รูปภาพขยายเต็มพื้นที่ Card
                Image.asset(
                  data.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: data.background,
                      child: Icon(
                        Icons.image_not_supported,
                        size: 35,
                        color: data.foreground,
                      ),
                    );
                  },
                ),
                // 2. เพิ่ม Gradient ด้านล่างเพื่อให้อ่านข้อความง่าย
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.15),
                        Colors.black.withOpacity(0.70),
                      ],

                      stops: const [0.35, 0.65, 1.0],
                    ),
                  ),
                ),
                // 3. แสดงชื่อเมนูด้านล่าง
                Positioned(
                  left: 4,
                  right: 4,
                  bottom: 9,
                  child: Text(
                    data.title,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.data, required this.onTap});
  final _HomeMenu data;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: data.background,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. รูปภาพเต็มพื้นที่ Card
              Image.asset(
                data.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: data.background,
                    child: Icon(
                      Icons.image_not_supported,
                      size: 40,
                      color: data.foreground,
                    ),
                  );
                },
              ),
              // 2. Gradient เพื่อให้ข้อความอ่านง่าย
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.15),
                      Colors.black.withOpacity(0.75),
                    ],
                    stops: const [0.35, 0.65, 1.0],
                  ),
                ),
              ),
              // 3. ชื่อกิจกรรมด้านล่าง
              Positioned(
                left: 5,
                right: 5,
                bottom: 12,
                child: Text(
                  data.title,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
