import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/screens/games_screens/game_products_list.dart';
import 'package:flutter/material.dart';
 import 'package:gateofgames/screens/user_screens/my_ads/ads_packages_perview_screen.dart';

class GamesListScreen extends StatefulWidget {
  final bool isNeedAppBar;
  const GamesListScreen({super.key, this.isNeedAppBar = false});

  @override
  State<GamesListScreen> createState() => _GamesListScreenState();
}

class _GamesListScreenState extends State<GamesListScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    var width = MediaQuery.of(context).size.width;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: !widget.isNeedAppBar
            ? null
            : AppBar(
                surfaceTintColor: AppColors.primary,
                backgroundColor: AppColors.primary,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white, semanticLabel: 'رجوع'),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  'الألعاب المتاحة',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                elevation: 2,
              ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 95,
                margin: EdgeInsets.symmetric(horizontal: width * 0.035),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.85), AppColors.coins.withOpacity(0.75)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.18), blurRadius: 12, offset: Offset(0, 6))],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdPackagesPage()));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(Icons.campaign, color: Colors.white, size: 34),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "ضع إعلانك هنا",
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'JannaR', letterSpacing: 0.2),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "روّج لنفسك مع باقات الإعلانات المميزة",
                                style: const TextStyle(fontSize: 14, color: Colors.white70, fontFamily: 'JannaR'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Icon(Icons.campaign, color: Colors.white, size: 34),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('games').orderBy('order').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('حدث خطأ أثناء تحميل الألعاب', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text('لا توجد ألعاب متاحة حالياً', style: TextStyle(color: Theme.of(context).colorScheme.onBackground)),
                    );
                  }
                  final games = snapshot.data!.docs;
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.83),
                        itemCount: games.length,
                        itemBuilder: (context, index) {
                          final gameDoc = games[index];
                          final game = gameDoc.data() as Map<String, dynamic>;
                          final gameId = gameDoc.id;
                          return _GameCard(
                            game: game,
                            gameId: gameId,
                            isDark: isDark,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GameProductsList(gameId: gameId, gameName: game['name']),
                                ),
                              );
                            },
                            index: index,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatefulWidget {
  final Map<String, dynamic> game;
  final String gameId;
  final bool isDark;
  final VoidCallback onTap;
  final int index;
  const _GameCard({required this.game, required this.gameId, required this.isDark, required this.onTap, required this.index});

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool _hovering = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = widget.isDark ? theme.colorScheme.surface : Colors.white;
    final textColor = widget.isDark ? theme.colorScheme.onSurface : AppColors.boldBlack;
    final badgeBg = widget.isDark ? Colors.red[700] : const Color.fromARGB(255, 255, 73, 73);
    final badgeNoOffers = widget.isDark ? Colors.grey[700] : Colors.grey[400];
    final badgeShadow = (widget.game['productsCount'] ?? 0) > 0 ? AppColors.primary : (badgeNoOffers ?? Colors.grey);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1.0),
      duration: Duration(milliseconds: 350 + (widget.index * 40)),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        var productsCount = widget.game['productsCount'] ?? 0;
        return AnimatedContainer(
          key: ValueKey(widget.gameId),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withOpacity(_hovering ? 0.22 : 0.12), blurRadius: _hovering ? 22 : 12, spreadRadius: _hovering ? 2 : 1, offset: const Offset(0, 6)),
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
            ],
            border: Border.all(color: AppColors.primary.withOpacity(0.08), width: 1.5),
          ),
          child: Material(
            color: Colors.transparent,
            child: Stack(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: widget.onTap,
                  onHover: (hovering) {
                    setState(() => _hovering = hovering);
                  },
                  child: Transform.scale(
                    scale: 0.8,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double cardHeight = constraints.maxHeight;
                        final double imageHeight = cardHeight * 0.6;
                        return Center(
                          child: SizedBox(
                            height: cardHeight,
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 75,
                                  child: widget.game['imageUrl'] != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(18),
                                          child: Stack(
                                            children: [
                                              Positioned.fill(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(18),
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                      colors: [Colors.transparent, widget.isDark ? Colors.black.withOpacity(0.10) : Colors.red.withOpacity(0.08)],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              FadeInImage(
                                                placeholder: AssetImage('assets/images/placeholder.png'),
                                                image: CachedNetworkImageProvider(widget.game['imageUrl'].toString()),
                                                width: double.infinity,
                                                fit: BoxFit.fitWidth,
                                                imageSemanticLabel: widget.game['name'] ?? 'صورة لعبة',
                                              ),
                                            ],
                                          ),
                                        )
                                      : Center(
                                          child: Icon(Icons.videogame_asset, color: AppColors.primary, size: imageHeight, semanticLabel: 'أيقونة لعبة'),
                                        ),
                                ),

                                /* 
                                
                                
                                name
""
(string)
pubg
FC sports
cod mobile
efootball
valorant
freefire
gensh in bak
zooba 
honer of
                                pubg
                                FC sports
                                cod mobile
                                efootball
                                valorant
                                freefire
                                gensh in bak
                                zooba 
                                honer of kings
""
(string)


url
"https://www.seagm.com/ar/ea-sports-fc-mobile-fc-points-egypt"
(string)



3
(map)


name
"cod mobile"
(string)


url
"https://store.callofdutymobile.com/ar-eg/codm"
(string)



4
(map)


name
"efootball"
(string)


url
"https://efootball-point.konami.net/error?code=503"
(string)



5
(map)


name
"valorant"
(string)


url
"https://www.codashop.com/ar-eg/valorant"
(string)



6
(map)


name
"freefire"

                                
                                 */
                                const SizedBox(height: 10),
                                Expanded(
                                  flex: 25,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        widget.game['name'] ?? 'بدون اسم',
                                        style: TextStyle(fontSize: 17, fontFamily: 'JannaR', color: textColor, fontWeight: FontWeight.bold, letterSpacing: 0.1),
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: AnimatedScale(
                    scale: productsCount > 0 ? 1.0 : 0.85,
                    duration: const Duration(milliseconds: 350),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: productsCount > 0 ? badgeBg : badgeNoOffers,
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), bottomRight: Radius.circular(12)),
                        boxShadow: [BoxShadow(color: badgeShadow.withOpacity(0.18), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_offer, color: Colors.white, size: 14, semanticLabel: 'عرض'),
                          const SizedBox(width: 3),
                          Text(
                            productsCount > 0 ? (productsCount == 1 ? 'عرض واحد' : '$productsCount عروض') : 'لا عروض',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_hovering)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
                      ),
                      child: Text(
                        'عرض المنتجات',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'JannaR'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
