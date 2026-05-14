import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String role;
  final String text;
  const ChatBubble({super.key, required this.role, required this.text});

  @override
  Widget build(BuildContext context) {
    final isUser  = role == 'user';
    final isError = role == 'error';

    final bgColor = isError
        ? const Color(0xFF7F1D1D).withOpacity(0.4)
        : isUser
            ? const Color(0xFFFF5A36).withOpacity(0.12)
            : const Color(0xFF1F2937);

    final borderColor = isError
        ? const Color(0xFFEF4444).withOpacity(0.4)
        : isUser
            ? const Color(0xFFFF5A36).withOpacity(0.3)
            : const Color(0xFF374151);

    final textColor = isError
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFF0EEE8);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(16),
            topRight:    const Radius.circular(16),
            bottomLeft:  Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  isError ? '⚠ ERROR' : '🦞 ASSISTANT',
                  style: const TextStyle(
                      color: Color(0xFFFF5A36),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2),
                ),
              ),
            Text(text,
                style: TextStyle(
                    color: textColor, fontSize: 14, height: 1.55)),
          ],
        ),
      ),
    );
  }
}
