import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/rating_provider.dart';

class RatingBottomSheet extends StatefulWidget {
  final int userId;
  final int foodItemId;
  final String foodTitle;

  const RatingBottomSheet({
    super.key,
    required this.userId,
    required this.foodItemId,
    required this.foodTitle,
  });

  @override
  State<RatingBottomSheet> createState() =>
      _RatingBottomSheetState();
}

class _RatingBottomSheetState
    extends State<RatingBottomSheet> {
  final TextEditingController
  _commentController =
  TextEditingController();

  double _selectedRating = 0;

  @override
  void initState() {
    super.initState();

    // load existing user rating if already submitted before
    final currentRating = context
        .read<RatingProvider>()
        .userRating;

    if (currentRating != null) {
      _selectedRating =
          currentRating.rating;

      _commentController.text =
          currentRating.comment ?? '';
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // prevent empty rating submission
    if (_selectedRating <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Please choose a rating first',
          ),
        ),
      );

      return;
    }

    final ratingProvider =
    context.read<RatingProvider>();

    final foodProvider =
    context.read<FoodProvider>();

    await SoundService.play(
      'success.mp3',
    );

    if (!mounted) return;

    // save rating and optional review comment
    await ratingProvider.submitRating(
      userId: widget.userId,
      foodItemId: widget.foodItemId,
      rating: _selectedRating,
      comment:
      _commentController.text
          .trim()
          .isEmpty
          ? null
          : _commentController.text
          .trim(),
    );

    if (!mounted) return;

    // refresh food list to update rating ui
    await foodProvider.loadFoods();

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: const Text(
          'Thanks! Your rating was saved',
        ),
        backgroundColor:
        AppColors.primaryDark,
        behavior:
        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context
        .watch<RatingProvider>()
        .isLoading;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context)
            .viewInsets
            .bottom,
      ),
      child: Container(
        padding:
        const EdgeInsets.fromLTRB(
          22,
          14,
          22,
          24,
        ),
        decoration:
        const BoxDecoration(
          color: AppColors.background,
          borderRadius:
          BorderRadius.vertical(
            top: Radius.circular(34),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius:
                  BorderRadius.circular(
                    999,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration:
                    const BoxDecoration(
                      color: AppColors
                          .warmYellowSoft,
                      shape:
                      BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: AppColors
                          .orangeDark,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        const Text(
                          'Rate this food',
                          style: TextStyle(
                            color: AppColors
                                .textDark,
                            fontSize: 22,
                            fontWeight:
                            FontWeight
                                .w900,
                          ),
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          widget.foodTitle,
                          maxLines: 1,
                          overflow:
                          TextOverflow
                              .ellipsis,
                          style:
                          const TextStyle(
                            color: AppColors
                                .textMedium,
                            fontSize: 14,
                            fontWeight:
                            FontWeight
                                .w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // star rating selection
              Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .center,
                children: List.generate(
                  5,
                      (index) {
                    final value =
                        index + 1.0;

                    final selected =
                        value <=
                            _selectedRating;

                    return GestureDetector(
                      onTap: () async {
                        await SoundService
                            .play(
                          'popup.mp3',
                        );

                        if (!mounted) {
                          return;
                        }

                        setState(() {
                          _selectedRating =
                              value;
                        });
                      },
                      child:
                      AnimatedScale(
                        scale: selected
                            ? 1.12
                            : 1,
                        duration:
                        const Duration(
                          milliseconds:
                          140,
                        ),
                        curve:
                        Curves.easeOut,
                        child: Padding(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          child: Icon(
                            selected
                                ? Icons
                                .star_rounded
                                : Icons
                                .star_border_rounded,
                            color: AppColors
                                .orange,
                            size: 42,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              // optional written review
              TextField(
                controller:
                _commentController,
                maxLines: 3,
                decoration:
                InputDecoration(
                  hintText:
                  'Write a short review optional...',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.all(
                    16,
                  ),
                  border:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      22,
                    ),
                    borderSide:
                    const BorderSide(
                      color:
                      AppColors.border,
                    ),
                  ),
                  enabledBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      22,
                    ),
                    borderSide:
                    const BorderSide(
                      color:
                      AppColors.border,
                    ),
                  ),
                  focusedBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      22,
                    ),
                    borderSide:
                    const BorderSide(
                      color: AppColors
                          .primaryDark,
                      width: 1.3,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : _submit,
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    AppColors
                        .primaryDark,
                    disabledBackgroundColor:
                    AppColors
                        .textLight,
                    foregroundColor:
                    Colors.white,
                    elevation: 0,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        24,
                      ),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child:
                    CircularProgressIndicator(
                      strokeWidth:
                      2.4,
                      color:
                      Colors.white,
                    ),
                  )
                      : const Text(
                    'Submit Rating',
                    style:
                    TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight
                          .w900,
                    ),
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