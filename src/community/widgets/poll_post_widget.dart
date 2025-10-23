import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../lib/Constants/colors.dart';
import '../models/poll_option_model.dart';

class PollPostWidget extends StatefulWidget {
  final List<PollOptionModel> pollOptions;
  final Function(String optionId)? onVote;
  final bool showResults;

  const PollPostWidget({
    super.key,
    required this.pollOptions,
    this.onVote,
    this.showResults = false,
  });

  @override
  State<PollPostWidget> createState() => _PollPostWidgetState();
}

class _PollPostWidgetState extends State<PollPostWidget>
    with TickerProviderStateMixin {
  String? selectedOptionId;
  bool hasVoted = false;
  late AnimationController _animationController;
  late List<Animation<double>> _percentageAnimations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Check if user has already voted
    hasVoted = widget.pollOptions.any((option) => option.hasUserVoted);
    
    _createPercentageAnimations();
  }

  void _createPercentageAnimations() {
    _percentageAnimations = widget.pollOptions.map((option) {
      return Tween<double>(
        begin: 0.0,
        end: option.percentage / 100.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ));
    }).toList();
  }

  @override
  void didUpdateWidget(PollPostWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pollOptions != oldWidget.pollOptions) {
      hasVoted = widget.pollOptions.any((option) => option.hasUserVoted);
      _createPercentageAnimations();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...widget.pollOptions.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          return _buildPollOption(option, index);
        }),
        if (!hasVoted && widget.onVote != null) _buildVoteButton(),
        if (hasVoted) _buildVoteStats(),
      ],
    );
  }

  Widget _buildPollOption(PollOptionModel option, int index) {
    final isSelected = selectedOptionId == option.id;
    final hasVotedForThis = option.hasUserVoted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: hasVoted || widget.onVote == null ? null : () => _selectOption(option.id!),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected 
                    ? primaryColor.value 
                    : (hasVotedForThis ? primaryColor.value : lightGrey.value),
                width: isSelected || hasVotedForThis ? 2 : 1,
              ),
              color: isSelected 
                  ? primaryColor.value.withOpacity(0.1)
                  : (hasVotedForThis ? primaryColor.value.withOpacity(0.1) : Colors.white),
            ),
            child: Stack(
              children: [
                if (hasVoted) _buildPercentageBar(option, index),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.text ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w500,
                            color: hasVotedForThis || isSelected 
                                ? primaryColor.value 
                                : darkGrey.value,
                          ),
                        ),
                      ),
                      if (hasVoted) _buildVoteCount(option),
                      if (isSelected || hasVotedForThis) 
                        Icon(
                          hasVotedForThis ? Icons.check_circle : Icons.radio_button_checked,
                          color: primaryColor.value,
                          size: 20,
                        )
                      else if (widget.onVote != null && !hasVoted)
                        Icon(
                          Icons.radio_button_unchecked,
                          color: grey2.value,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPercentageBar(PollOptionModel option, int index) {
    return AnimatedBuilder(
      animation: _percentageAnimations[index],
      builder: (context, child) {
        if (widget.pollOptions.isEmpty) return const SizedBox.shrink();
        
        return Container(
          height: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                primaryColor.value.withOpacity(0.2),
                primaryColor.value.withOpacity(0.1),
              ],
            ),
          ),
          width: MediaQuery.of(context).size.width * 
              (0.8 * _percentageAnimations[index].value),
        );
      },
    );
  }

  Widget _buildVoteCount(PollOptionModel option) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: Text(
        '${option.votes} votes',
        style: TextStyle(
          fontSize: 12,
          fontFamily: "Nunito Sans",
          fontWeight: FontWeight.w600,
          color: primaryColor.value,
        ),
      ),
    );
  }

  Widget _buildVoteButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      child: ElevatedButton(
        onPressed: selectedOptionId != null ? _submitVote : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor.value,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(
          'Vote',
          style: TextStyle(
            fontSize: 16,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildVoteStats() {
    final totalVotes = widget.pollOptions.fold<int>(0, (sum, option) => sum + option.votes);
    
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightGrey.value,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$totalVotes total votes',
            style: TextStyle(
              fontSize: 12,
              fontFamily: "Nunito Sans",
              color: grey2.value,
            ),
          ),
          Text(
            'Poll ended',
            style: TextStyle(
              fontSize: 12,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w600,
              color: primaryColor.value,
            ),
          ),
        ],
      ),
    );
  }

  void _selectOption(String optionId) {
    setState(() {
      selectedOptionId = optionId;
    });
  }

  void _submitVote() {
    if (selectedOptionId != null && widget.onVote != null) {
      widget.onVote!(selectedOptionId!);
      
      // Start animation after vote
      _animationController.forward();
      
      setState(() {
        hasVoted = true;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (hasVoted && widget.showResults) {
      // Start animation when showing results
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _animationController.forward();
      });
    }
  }
}
