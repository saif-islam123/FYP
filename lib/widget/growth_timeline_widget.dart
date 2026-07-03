import 'package:flutter/material.dart';
import '../models/crop_growth_model.dart';

class GrowthTimelineWidget extends StatefulWidget {
  final String cropName;
  final List<CropGrowthStage> growthStages;
  final Function(CropGrowthStage)? onStageSelected;

  const GrowthTimelineWidget({
    super.key,
    required this.cropName,
    required this.growthStages,
    this.onStageSelected,
  });

  @override
  State<GrowthTimelineWidget> createState() => _GrowthTimelineWidgetState();
}

class _GrowthTimelineWidgetState extends State<GrowthTimelineWidget> {
  int _selectedStageIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Visual Timeline
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(widget.growthStages.length, (index) {
                final stage = widget.growthStages[index];
                final isSelected = _selectedStageIndex == index;
                final isCompleted = index < _selectedStageIndex;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedStageIndex = index;
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      if (widget.onStageSelected != null) {
                        widget.onStageSelected!(stage);
                      }
                    });
                  },
                  child: SizedBox(
                    width: 100,
                    child: Column(
                      children: [
                        // Timeline connector line
                        if (index > 0)
                          Container(
                            width: 60,
                            height: 2,
                            color:
                                isCompleted ? Colors.green : Colors.grey[300],
                            margin: const EdgeInsets.only(bottom: 8),
                          ),

                        // Stage icon circle
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient:
                                isSelected
                                    ? const LinearGradient(
                                      colors: [
                                        Color(0xFF43A047),
                                        Color(0xFF2E7D32),
                                      ],
                                    )
                                    : (isCompleted
                                        ? const LinearGradient(
                                          colors: [
                                            Color(0xFF66BB6A),
                                            Color(0xFF43A047),
                                          ],
                                        )
                                        : null),
                            color:
                                !isSelected && !isCompleted
                                    ? Colors.grey[200]
                                    : null,
                            border:
                                isSelected
                                    ? Border.all(color: Colors.white, width: 3)
                                    : null,
                            boxShadow:
                                isSelected
                                    ? [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.4),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                    : null,
                          ),
                          child: Center(
                            child: Text(
                              stage.icon,
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stage.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                            color:
                                isSelected
                                    ? Colors.green[800]
                                    : Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? Colors.green[50]
                                    : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            stage.duration,
                            style: TextStyle(
                              fontSize: 9,
                              color:
                                  isSelected
                                      ? Colors.green[800]
                                      : Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Stage details carousel
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _selectedStageIndex = index;
              });
              if (widget.onStageSelected != null) {
                widget.onStageSelected!(widget.growthStages[index]);
              }
            },
            itemCount: widget.growthStages.length,
            itemBuilder: (context, index) {
              final stage = widget.growthStages[index];
              return _buildStageDetailCard(stage);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStageDetailCard(CropGrowthStage stage) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stage header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[50]!, Colors.green[100]!],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.2),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      stage.icon,
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stage.subtitle,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stage details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoSection(
                    "📋 Key Activities",
                    stage.activities,
                    Icons.check_circle_outline,
                    Colors.green,
                  ),
                  const SizedBox(height: 20),
                  _buildInfoSection(
                    "💡 Expert Tips",
                    stage.tips,
                    Icons.lightbulb_outline,
                    Colors.orange,
                  ),
                  const SizedBox(height: 20),
                  _buildInfoSection(
                    "⚠️ Precautions",
                    stage.precautions,
                    Icons.warning_amber_rounded,
                    Colors.red,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
    String title,
    List<String> items,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children:
                  items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "• ",
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(child: Text(item)),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
