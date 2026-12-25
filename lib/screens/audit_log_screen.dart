import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/audit_log_model.dart';
import '../services/audit_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../view_models/audit_viewmodel.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/app_text_field.dart';

/// The audit log: who changed what and when, newest first, with two filters.
///
/// It asks for the entries in pages and brings the next one when the list is
/// scrolled near its end. A failed request is told in a floating notice.
class AuditLogScreen extends StatefulWidget {
  /// Brings the entries of the log; a test may pass its own.
  final AuditService? auditService;

  /// Creates the audit log; a test may pass its own [auditService].
  const AuditLogScreen({super.key, this.auditService});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  /// Distance to the end of the list from which the next page is asked for.
  static const double _loadMoreDistance = 200;

  /// Height of the block that holds the place of an entry while it loads.
  static const double _entrySkeletonHeight = 104;

  /// Blocks painted while the first page loads.
  static const int _skeletonEntries = 5;

  late final AuditViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();

  /// Kind of record chosen in the filter; null means all of them.
  String? _selectedEntity;
  final TextEditingController _entityIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = AuditViewModel(widget.auditService ?? AuditService());
    _viewModel.addListener(_onViewModelChange);
    _scrollController.addListener(_onScroll);
    _viewModel.loadLogs();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - _loadMoreDistance) {
      _viewModel.loadMoreLogs();
    }
  }

  void _onViewModelChange() {
    if (_viewModel.errorMessage != null) {
      UIHelpers.showSnackBar(context, _viewModel.errorMessage!);
      _viewModel.clearError();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _entityIdController.dispose();
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  /// Asks for the log again with what the two filters hold.
  Future<void> _loadWithFilters() {
    return _viewModel.loadLogs(
      entityName: _selectedEntity,
      entityId: _entityIdController.text.trim(),
    );
  }

  void _applyFilters() {
    // Closes the keyboard of a phone before the list changes.
    FocusScope.of(context).unfocus();
    _loadWithFilters();
  }

  /// Opens the sheet with what an entry changed, as indented JSON.
  void _showChanges(AuditLogModel log) {
    if (log.changes == null || log.changes!.isEmpty) return;

    final prettyJson = const JsonEncoder.withIndent('  ').convert(log.changes);

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => _ChangesSheet(
        summary:
            '${auditActionLabel(log.action)}: '
            '${auditEntityLabel(log.entityName)} #${log.entityId}',
        json: prettyJson,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Historial de auditoría'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Material(
              color: AppColors.surface,
              shape: const Border(bottom: BorderSide(color: AppColors.line)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: AppContent(child: _buildFilters(context)),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) => _buildEntries(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The two filters and the button that applies them: one below the other
  /// on a phone and in a row from there on.
  Widget _buildFilters(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    final entity = AppDropdown<String?>(
      label: 'Entidad',
      initialValue: _selectedEntity,
      items: const [
        AppDropdownItem(value: null, label: 'Todas'),
        AppDropdownItem(value: 'User', label: 'Usuarios'),
        AppDropdownItem(value: 'TouristService', label: 'Paquetes'),
      ],
      onChanged: (value) => _selectedEntity = value,
    );
    final entityId = AppTextField(
      label: 'ID o cédula',
      controller: _entityIdController,
    );
    // The button waits while the log is being asked for, so the same filter
    // is not sent twice.
    final apply = ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => AppButton.secondary(
        label: 'Filtrar',
        icon: Icons.search_outlined,
        expand: isMobile,
        isLoading: _viewModel.isLoading,
        onPressed: _applyFilters,
      ),
    );

    if (isMobile) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          entity,
          const SizedBox(height: AppSpacing.md),
          entityId,
          const SizedBox(height: AppSpacing.md),
          apply,
        ],
      );
    }

    return Row(
      // The button lines up with the fields, not with their labels.
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: entity),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: entityId),
        const SizedBox(width: AppSpacing.md),
        apply,
      ],
    );
  }

  /// The part of the page that depends on the request: loading, empty or the
  /// list of entries.
  Widget _buildEntries() {
    if (_viewModel.isLoading && _viewModel.logs.isEmpty) {
      return const AppContent(
        child: Padding(
          padding: EdgeInsets.only(top: AppSpacing.md),
          child: AppSkeletonList(
            itemHeight: _entrySkeletonHeight,
            count: _skeletonEntries,
          ),
        ),
      );
    }

    if (_viewModel.logs.isEmpty) {
      return const AppContent(
        child: AppEmptyState(
          message:
              'No hay registros de auditoría que coincidan con la búsqueda.',
        ),
      );
    }

    final logs = _viewModel.logs;

    return RefreshIndicator(
      onRefresh: _loadWithFilters,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        itemCount: logs.length + (_viewModel.hasMoreData ? 1 : 0),
        itemBuilder: (context, index) {
          // After the last entry, the place of the page that comes next.
          if (index == logs.length) {
            return const AppContent(
              child: AppSkeletonList(
                itemHeight: _entrySkeletonHeight,
                count: 1,
              ),
            );
          }

          final log = logs[index];
          final hasChanges = log.changes != null && log.changes!.isNotEmpty;

          return AppContent(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _AuditEntryCard(
                log: log,
                onShowChanges: hasChanges ? () => _showChanges(log) : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One entry of the log: what was done, to which record, by whom and when.
///
/// What was done is told by its word and by its colour, so the colour is not
/// the only signal. The record and the author can be selected, to copy them.
class _AuditEntryCard extends StatelessWidget {
  final AuditLogModel log;

  /// Opens what the entry changed. With null the entry has nothing to show
  /// and the button is not painted.
  final VoidCallback? onShowChanges;

  const _AuditEntryCard({required this.log, required this.onShowChanges});

  /// Colour of each kind of action; one the client does not know is muted.
  Color get _actionColor => switch (log.action) {
    'CREATE' => AppColors.positive,
    'UPDATE' => AppColors.info,
    'SOFT_DELETE' => AppColors.danger,
    'RECOVER' => AppColors.forest,
    _ => AppColors.inkMuted,
  };

  /// The moment of the entry in the time of the device: day/month/year and
  /// hour:minutes.
  String get _formattedDate {
    final time = log.timestamp.toLocal();
    final minutes = time.minute.toString().padLeft(2, '0');
    return '${time.day}/${time.month}/${time.year} ${time.hour}:$minutes';
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  auditActionLabel(log.action),
                  style: AppTextStyles.labelStrong.copyWith(
                    color: _actionColor,
                  ),
                ),
                SelectableText(
                  '${auditEntityLabel(log.entityName)} #${log.entityId}',
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: AppSpacing.xxs),
                SelectableText(
                  'Ejecutado por: ${log.performedBy}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                Text(
                  _formattedDate,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          if (onShowChanges != null) ...[
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              tooltip: 'Ver cambios',
              icon: const Icon(Icons.data_object_outlined),
              color: AppColors.info,
              constraints: const BoxConstraints(
                minWidth: AppSizes.touchTarget,
                minHeight: AppSizes.touchTarget,
              ),
              onPressed: onShowChanges,
            ),
          ],
        ],
      ),
    );
  }
}

/// The sheet with what an entry changed. The JSON scrolls inside its box and
/// can be selected; it is written in the text family of the client, because
/// no fixed-width family is bundled.
class _ChangesSheet extends StatelessWidget {
  /// What the entry did and to which record.
  final String summary;

  /// The changes, already indented.
  final String json;

  const _ChangesSheet({required this.summary, required this.json});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Datos del cambio',
              style: AppTextStyles.labelStrong.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(summary, style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: AppRadii.card,
                  border: Border.all(color: AppColors.line),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: SelectableText(json, style: AppTextStyles.bodySmall),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
