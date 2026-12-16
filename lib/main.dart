import 'package:material_ui/material_ui.dart';

import 'data.dart';

void main() {
  runApp(const DocumentApp());
}

class DocumentApp extends StatelessWidget {
  const DocumentApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2B59C3),
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: colorScheme.surfaceContainerLowest,
        appBarTheme: AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 1,
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        dividerTheme: DividerThemeData(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          thickness: 1,
        ),
      ),
      home: DocumentScreen(
        document: Document(),
      ),
    );
  }
}

class DocumentScreen extends StatefulWidget {
  final Document document;

  const DocumentScreen({
    required this.document,
    super.key,
  });

  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  final Map<int, bool> _checkedOverrides = {};

  @override
  void didUpdateWidget(covariant DocumentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.document != widget.document) {
      _checkedOverrides.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    ({String title, DateTime modified, List<Block> blocks})? parsed;
    FormatException? parseError;

    try {
      final (title, :modified) = widget.document.metadata;
      final blocks = widget.document.getBlocks();
      parsed = (title: title, modified: modified, blocks: blocks);
    } on FormatException catch (error) {
      parseError = error;
    }

    final appBarTitle = parsed?.title ?? 'Document';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appBarTitle,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          final horizontalPadding = isWide ? 32.0 : 16.0;

          if (parseError != null) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: EdgeInsets.all(horizontalPadding),
                  child: _DocumentErrorState(message: parseError.message),
                ),
              ),
            );
          }

          final data = parsed!;
          final formattedModifiedDate = formatDate(data.modified);
          final blocks = data.blocks;

          if (blocks.isEmpty) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: EdgeInsets.all(horizontalPadding),
                  child: _DocumentEmptyState(
                    formattedModifiedDate: formattedModifiedDate,
                  ),
                ),
              ),
            );
          }

          var totalTasks = 0;
          var completedCount = 0;
          for (var i = 0; i < blocks.length; i++) {
            if (blocks[i] case CheckboxBlock(:final isChecked)) {
              totalTasks++;
              if (_checkedOverrides[i] ?? isChecked) {
                completedCount++;
              }
            }
          }

          return SelectionArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isWide ? 28 : 16,
                  ),
                  itemCount: blocks.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _DocumentHeader(
                          title: data.title,
                          formattedModifiedDate: formattedModifiedDate,
                          completedTasks: completedCount,
                          totalTasks: totalTasks,
                          isWide: isWide,
                        ),
                      );
                    }
                    final blockIndex = index - 1;
                    final block = blocks[blockIndex];
                    final effectiveBlock = switch (block) {
                      CheckboxBlock(:final text, :final isChecked) =>
                        CheckboxBlock(
                          text,
                          _checkedOverrides[blockIndex] ?? isChecked,
                        ),
                      _ => block,
                    };
                    return BlockWidget(
                      block: effectiveBlock,
                      onCheckboxChanged: (value) {
                        setState(() {
                          _checkedOverrides[blockIndex] = value;
                        });
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DocumentHeader extends StatelessWidget {
  final String title;
  final String formattedModifiedDate;
  final int completedTasks;
  final int totalTasks;
  final bool isWide;

  const _DocumentHeader({
    required this.title,
    required this.formattedModifiedDate,
    required this.completedTasks,
    required this.totalTasks,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isWide ? 24 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: (isWide
                      ? theme.textTheme.headlineMedium
                      : theme.textTheme.headlineSmall)
                  ?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MetadataBadge(
                  icon: Icons.schedule_rounded,
                  label: 'Last modified: $formattedModifiedDate',
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  foregroundColor: colorScheme.onSurfaceVariant,
                ),
                if (totalTasks > 0)
                  _MetadataBadge(
                    icon: Icons.task_alt_rounded,
                    label: '$completedTasks / $totalTasks tasks completed',
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _MetadataBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentEmptyState extends StatelessWidget {
  final String formattedModifiedDate;

  const _DocumentEmptyState({
    required this.formattedModifiedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 40,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'No content blocks yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Last modified: $formattedModifiedDate',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentErrorState extends StatelessWidget {
  final String message;

  const _DocumentErrorState({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to render document',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class BlockWidget extends StatelessWidget {
  final Block block;
  final ValueChanged<bool>? onCheckboxChanged;

  const BlockWidget({
    required this.block,
    this.onCheckboxChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return switch (block) {
      HeaderBlock(:final text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 6),
            const Divider(height: 1),
          ],
        ),
      ),
      ParagraphBlock(:final text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.6,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      CheckboxBlock(:final text, :final isChecked) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: _CheckboxBlockTile(
          text: text,
          isChecked: isChecked,
          onChanged: onCheckboxChanged,
        ),
      ),
    };
  }
}

class _CheckboxBlockTile extends StatelessWidget {
  final String text;
  final bool isChecked;
  final ValueChanged<bool>? onChanged;

  const _CheckboxBlockTile({
    required this.text,
    required this.isChecked,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: isChecked
          ? colorScheme.primaryContainer.withValues(alpha: 0.28)
          : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isChecked
              ? colorScheme.primary.withValues(alpha: 0.35)
              : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onChanged == null ? null : () => onChanged!(!isChecked),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Checkbox(
                value: isChecked,
                onChanged: onChanged == null
                    ? null
                    : (value) => onChanged!(value ?? false),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isChecked
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                    decoration: isChecked ? TextDecoration.lineThrough : null,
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

String formatDate(DateTime dateTime) {
  final difference = dateTime.difference(DateTime.now());
  return switch (difference) {
    Duration(inDays: 0) => 'today',
    Duration(inDays: 1) => 'tomorrow',
    Duration(inDays: -1) => 'yesterday',
    Duration(inDays: final days) when days > 7 => '${days ~/ 7} weeks from now',
    Duration(inDays: final days) when days < -7 =>
      '${days.abs() ~/ 7} weeks ago',
    Duration(inDays: final days, isNegative: true) =>
      '${days.abs()} days ago',
    Duration(inDays: final days) => '$days days from now',
  };
}
