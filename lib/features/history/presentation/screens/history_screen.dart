import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../chat/presentation/providers/chat_state.dart';
import '../providers/history_provider.dart';
import '../utils/chat_search.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openChat(String chatId) async {
    final historyAsync = ref.read(chatHistoryProvider);

    final chats = historyAsync.valueOrNull;

    if (chats == null) return;

    final selectedChat = chats.where((chat) => chat.id == chatId).firstOrNull;

    if (selectedChat == null) return;

    // Restore the selected conversation.
    ref.read(chatControllerProvider.notifier).loadChat(selectedChat);

    if (!mounted) return;

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(chatHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search conversations...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();

                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),

              error: (error, stackTrace) => Center(
                child: Text(
                  'Unable to load chat history.\n$error',
                  textAlign: TextAlign.center,
                ),
              ),

              data: (chats) {
                final filteredChats = searchChats(chats, _searchQuery);

                if (chats.isEmpty) {
                  return _buildEmptyState('No conversations yet.');
                }

                if (filteredChats.isEmpty) {
                  return _buildEmptyState('No conversations found.');
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(chatHistoryProvider);
                    await ref.read(chatHistoryProvider.future);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: filteredChats.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final chat = filteredChats[index];

                      final lastMessage = chat.messages.isEmpty
                          ? 'No messages'
                          : chat.messages.last.content;

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(child: const Icon(Icons.pets)),
                          title: Text(
                            chat.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            lastMessage.isEmpty
                                ? 'Response in progress'
                                : lastMessage,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            _formatDate(chat.updatedAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          onTap: () => _openChat(chat.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history_rounded, size: 56),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
