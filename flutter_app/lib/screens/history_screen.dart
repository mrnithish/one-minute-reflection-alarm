import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/reflection_provider.dart';
import '../models/reflection_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reflectionProvider = Provider.of<ReflectionProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: reflectionProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : reflectionProvider.reflections.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No reflections yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reflectionProvider.reflections.length,
                  itemBuilder: (context, index) {
                    final reflection = reflectionProvider.reflections[index];
                    return _ReflectionCard(reflection: reflection);
                  },
                ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  final ReflectionModel reflection;

  const _ReflectionCard({required this.reflection});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, y');
    final timeFormat = DateFormat('h:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          _showReflectionDetails(context);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateFormat.format(reflection.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  if (!reflection.synced)
                    Icon(
                      Icons.cloud_off,
                      size: 16,
                      color: Colors.orange,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                reflection.prompt,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                reflection.responseText.length > 100
                    ? '${reflection.responseText.substring(0, 100)}...'
                    : reflection.responseText,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (reflection.audioPath != null || reflection.audioUrl != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.mic, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Voice recording available',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReflectionDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('MMMM d, y').format(reflection.createdAt),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  reflection.prompt,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                Text(
                  reflection.responseText,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (reflection.audioPath != null || reflection.audioUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Implement audio playback
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Audio playback coming soon')),
                        );
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play Recording'),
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


