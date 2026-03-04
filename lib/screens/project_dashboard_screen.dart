import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/diagram_scan.dart';
import '../models/project.dart';
import '../providers/project_provider.dart';
import '../providers/settings_provider.dart';
import '../services/pdf_service.dart';
import '../utils/app_colors.dart';
import '../widgets/background_container.dart';
import 'motor_input_screen.dart';
import 'feeder_input_screen.dart';
import 'voltage_drop_input_screen.dart';

const _detailCardColor = Color(0xFF132338);
const _detailCardBorder = Color(0x26FFFFFF);

class ProjectDashboardScreen extends StatelessWidget {
  const ProjectDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final projectProvider = context.watch<ProjectProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'PROJECTS',
          style: GoogleFonts.shareTechMono(
            fontSize: 22,
            color: AppColors.electricOrange,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.transparent,
      body: BackgroundContainer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Organize calculations by real-world projects to keep your audits and submissions tidy.',
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                _buildScanBlueprintCard(context),
                const SizedBox(height: 16),
                _buildScanBlueprintActions(context, projectProvider),
                const SizedBox(height: 16),
                Expanded(child: _buildProjectBody(context, projectProvider)),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: projectProvider.hasUser
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateProjectSheet(context),
              backgroundColor: AppColors.electricOrange,
              label: const Text('New Project'),
              icon: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildScanBlueprintCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.electricYellow),
              const SizedBox(width: 8),
              Text(
                'AI Blueprint Scanner',
                style: GoogleFonts.shareTechMono(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Upload unifilar diagrams (images or PDFs), let Volt.AI extract feeders and circuits, and attach results to your projects.',
            style: TextStyle(color: Colors.white70, height: 1.3),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _ScanStepChip(label: 'Upload diagram assets'),
              _ScanStepChip(label: 'AI extraction pipeline'),
              _ScanStepChip(label: 'Attach to project'),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _showScanModal(context),
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload Blueprint'),
          ),
        ],
      ),
    );
  }

  Widget _buildScanBlueprintActions(
    BuildContext context,
    ProjectProvider provider,
  ) {
    final isDisabled = !provider.hasUser;
    return OutlinedButton.icon(
      onPressed: isDisabled ? null : () => _showScanModal(context),
      icon: const Icon(Icons.document_scanner_outlined),
      label: Text(isDisabled ? 'Sign in to scan blueprints' : 'Scan Blueprint'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.electricOrange,
        side: const BorderSide(color: AppColors.electricOrange),
      ),
    );
  }

  void _showScanModal(BuildContext context) {
    final provider = context.read<ProjectProvider>();
    final projects = provider.projects;

    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a project first to upload blueprints.'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF091724),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Blueprint',
                style: GoogleFonts.shareTechMono(
                  fontSize: 20,
                  color: AppColors.electricOrange,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select a project to attach the diagram to:',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              for (final project in projects)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openUploadSheet(context, project);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.folder,
                            color: AppColors.electricOrange,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              project.name,
                              style: GoogleFonts.shareTechMono(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.white30,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openUploadSheet(BuildContext context, ProjectRecord project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BlueprintUploadSheet(
        project: project,
        onUploadComplete: () => _showProjectDetail(context, project),
      ),
    );
  }

  Widget _buildProjectBody(BuildContext context, ProjectProvider provider) {
    if (!provider.hasUser) {
      return _buildLockedState(context);
    }

    if (provider.isLoading && provider.projects.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.projects.isEmpty) {
      return _buildEmptyState(context);
    }

    return RefreshIndicator(
      onRefresh: provider.loadProjects,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: provider.projects.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final project = provider.projects[index];
          return GestureDetector(
            onTap: () => _showProjectDetail(context, project),
            child: _ProjectCard(project: project),
          );
        },
      ),
    );
  }

  Widget _buildLockedState(BuildContext context) {
    return _InfoCard(
      icon: Icons.lock_outline,
      title: 'Sign in required',
      message:
          'Authenticate with a registered email to create and manage project workspaces.',
      actionLabel: 'Close',
      onAction: () => Navigator.of(context).pop(),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return _InfoCard(
      icon: Icons.folder_open,
      title: 'No projects found',
      message:
          'Create a new project to organize your calculations and diagrams.',
      actionLabel: 'Create Project',
      onAction: () => _showCreateProjectSheet(context),
    );
  }

  void _showCreateProjectSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _NewProjectSheet(),
    );
  }

  void _showProjectDetail(BuildContext context, ProjectRecord project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _ProjectDetailSheet(
        project: project,
        onScanTap: () {
          Navigator.of(sheetContext).pop();
          _openUploadSheet(context, project);
        },
      ),
    );
  }
}

class _CalculationDetailSheet extends StatefulWidget {
  const _CalculationDetailSheet({required this.calc, required this.necEdition});

  final ProjectCalculation calc;
  final String necEdition;

  @override
  State<_CalculationDetailSheet> createState() =>
      _CalculationDetailSheetState();
}

class _CalculationDetailSheetState extends State<_CalculationDetailSheet> {
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final calc = widget.calc;
    final handle = Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(top: 12, bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            handle,
            Text(
              calc.calcType.replaceAll('_', ' ').toUpperCase(),
              style: GoogleFonts.shareTechMono(
                fontSize: 18,
                color: AppColors.electricOrange,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formattedDate(calc.createdAt),
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatusChip(label: 'Status', status: calc.status ?? 'INFO'),
                _StatusChip(label: 'Calc ID', value: calc.id),
              ],
            ),
            const SizedBox(height: 20),
            _KeyValueSection(title: 'Inputs', data: calc.inputs),
            const SizedBox(height: 20),
            _KeyValueSection(title: 'Results', data: calc.results),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isExporting ? null : () => _exportPdf(context),
                icon: _isExporting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf),
                label: Text(
                  _isExporting ? 'GENERATING...' : 'EXPORT PDF',
                  style: GoogleFonts.shareTechMono(fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context) async {
    setState(() => _isExporting = true);

    try {
      final inputs = widget.calc.inputs;
      final results = widget.calc.results;
      final voltage = (inputs['voltage'] as num?)?.toDouble() ?? 480.0;
      final voltageInt = voltage.round();
      final phase = (inputs['phase'] as num?)?.toInt() ?? 3;

      if (widget.calc.calcType == 'feeder') {
        final baseAmps = (results['base_amps'] as num?)?.toDouble() ?? 0.0;
        final phaseFactor = phase == 3 ? 1.732 : 1.0;
        final kva = (baseAmps * voltage * phaseFactor) / 1000.0;

        await PdfService.generateFeederReport(
          loadKva: kva,
          voltage: voltageInt,
          phase: phase,
          results: results,
          necEdition: widget.necEdition,
          procedureMarkdown: 'Saved calculation detail',
        );
      } else if (widget.calc.calcType == 'voltage_drop') {
        await PdfService.generateVoltageDropReport(
          inputValue: results['input_load_value'] ?? inputs['hp'] ?? 0,
          inputType: results['input_load_type'] ?? 'current',
          voltage: voltageInt,
          phase: phase,
          results: results,
          necEdition: widget.necEdition,
          procedureMarkdown: 'Saved calculation detail',
        );
      } else {
        final hp = (inputs['hp'] as num?)?.toDouble() ?? 0.0;
        await PdfService.generateAndShareReport(
          hp: hp,
          voltage: voltageInt,
          phase: phase,
          results: results,
          necEdition: widget.necEdition,
          procedureMarkdown: 'Saved calculation detail',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to export PDF: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  String _formattedDate(DateTime? date) {
    if (date == null) return '';
    return '${date.month}/${date.day}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, this.value, this.status});

  final String label;
  final String? value;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final display = status ?? value ?? label;
    final bg = status == 'PASS'
        ? Colors.green.withOpacity(0.15)
        : status == 'FAIL'
        ? Colors.red.withOpacity(0.2)
        : Colors.white.withOpacity(0.05);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        display,
        style: GoogleFonts.shareTechMono(fontSize: 11, color: Colors.white),
      ),
    );
  }
}

class _KeyValueSection extends StatelessWidget {
  const _KeyValueSection({required this.title, required this.data});

  final String title;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _detailCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _detailCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 13),
          ),
          const SizedBox(height: 12),
          for (final entry in data.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      _formatKey(entry.key),
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Text(
                      _formatValue(entry.value),
                      style: GoogleFonts.shareTechMono(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _formatKey(String key) {
    return key
        .split('_')
        .map(
          (part) =>
              part.isEmpty ? part : part[0].toUpperCase() + part.substring(1),
        )
        .join(' ');
  }

  static String _formatValue(dynamic value) {
    if (value is num) {
      return value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
    }
    return '$value';
  }
}

class _ProjectDetailSheet extends StatefulWidget {
  const _ProjectDetailSheet({required this.project, required this.onScanTap});

  final ProjectRecord project;
  final VoidCallback onScanTap;

  @override
  State<_ProjectDetailSheet> createState() => _ProjectDetailSheetState();
}

class _ProjectDetailSheetState extends State<_ProjectDetailSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProjectProvider>();
      if (!provider.hasLoadedScans(widget.project.id)) {
        provider.loadDiagramScans(widget.project.id);
      }
      if (!provider.hasLoadedCalcs(widget.project.id)) {
        provider.loadProjectCalculations(widget.project.id);
      }
    });
  }

  void _showCalculationDetails(ProjectCalculation calc) {
    final necEdition = context.read<SettingsProvider>().settings.necEdition;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF071524),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _CalculationDetailSheet(calc: calc, necEdition: necEdition),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectProvider>();
    final calculations = provider.calculationsFor(widget.project.id);
    final calcLoading = provider.isCalcLoading(widget.project.id);

    return StreamBuilder<List<DiagramScan>>(
      stream: provider.diagramScansStream(widget.project.id),
      initialData: provider.diagramScansFor(widget.project.id),
      builder: (context, snapshot) {
        final scans =
            snapshot.data ?? provider.diagramScansFor(widget.project.id);
        final scansWaiting =
            snapshot.connectionState == ConnectionState.waiting &&
            scans.isEmpty;
        final isLoading = calcLoading || scansWaiting;
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF0B1A2A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.project.name,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 20,
                      color: AppColors.electricOrange,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Project overview and blueprint scans',
                    style: GoogleFonts.roboto(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProjectSummaryRow(project: widget.project),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Saved Calculations',
                        style: GoogleFonts.shareTechMono(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      if (calculations.isNotEmpty)
                        TextButton.icon(
                          onPressed: () async {
                            final settings = context
                                .read<SettingsProvider>()
                                .settings;
                            try {
                              await PdfService.generateConsolidatedReport(
                                project: widget.project,
                                calculations: calculations,
                                necEdition: settings.necEdition,
                              );
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to generate report: $e',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.picture_as_pdf,
                            size: 16,
                            color: AppColors.electricCyan,
                          ),
                          label: Text(
                            'Full Report',
                            style: GoogleFonts.shareTechMono(
                              fontSize: 12,
                              color: AppColors.electricCyan,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 0,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isLoading && calculations.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (calculations.isEmpty)
                    _ProjectEmptyCalcsState()
                  else
                    Column(
                      children: [
                        for (final calc in calculations)
                          _CalculationTile(
                            calc: calc,
                            onTap: () => _showCalculationDetails(calc),
                          ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Blueprint Scans',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (isLoading && scans.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (scans.isEmpty)
                    _ProjectEmptyState(onScanTap: widget.onScanTap)
                  else
                    Column(
                      children: [
                        for (final scan in scans) _DiagramScanTile(scan: scan),
                        const SizedBox(height: 12),
                        _ProjectScanButton(onPressed: widget.onScanTap),
                      ],
                    ),
                  if (!isLoading && scans.isEmpty) const SizedBox(height: 12),
                  if (!isLoading && scans.isEmpty)
                    _ProjectScanButton(onPressed: widget.onScanTap),
                  const SizedBox(height: 24),
                  Text(
                    'Next actions',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _NextActionTile(
                    icon: Icons.settings_input_component,
                    title: 'Motor Circuit',
                    subtitle: 'Calculate motor branch circuit requirements.',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              MotorInputScreen(project: widget.project),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _NextActionTile(
                    icon: Icons.account_tree_rounded,
                    title: 'Feeder Circuit',
                    subtitle: 'Size general feeder conductors and protection.',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              FeederInputScreen(project: widget.project),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _NextActionTile(
                    icon: Icons.trending_down,
                    title: 'Voltage Drop',
                    subtitle: 'Verify voltage drop for long runs.',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              VoltageDropInputScreen(project: widget.project),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _NextActionTile(
                    icon: Icons.rule_folder,
                    title: 'Compliance & Audit',
                    subtitle:
                        'Phase 2 will add automated checklists per project.',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProjectSummaryRow extends StatelessWidget {
  const _ProjectSummaryRow({required this.project});

  final ProjectRecord project;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _detailCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _detailCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SummaryStat(
                label: 'Calcs',
                value: '${project.calculationCount}',
              ),
              _SummaryStat(label: 'Diagrams', value: '${project.diagramCount}'),
              _SummaryStat(
                label: 'Created',
                value: project.createdAt != null
                    ? '${project.createdAt!.month}/${project.createdAt!.day}'
                    : 'Syncing',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (project.code?.isNotEmpty ?? false)
            _SummaryLine(label: 'Code', value: project.code!),
          if (project.location?.isNotEmpty ?? false)
            _SummaryLine(label: 'Location', value: project.location!),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectEmptyState extends StatelessWidget {
  const _ProjectEmptyState({required this.onScanTap});

  final VoidCallback onScanTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _detailCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _detailCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No diagrams yet',
            style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Text(
            'Upload a unifilar diagram (image or PDF) to let Volt.AI extract feeders and circuits automatically.',
            style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onScanTap,
            icon: const Icon(
              Icons.upload_file,
              color: AppColors.electricOrange,
            ),
            label: const Text('Upload Blueprint'),
          ),
        ],
      ),
    );
  }
}

class _ProjectEmptyCalcsState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _detailCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _detailCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No calculations saved',
            style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Text(
            'Run a Motor, Feeder, or Voltage Drop calculation from the main menu and choose "Save to Project" to link it here.',
            style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _CalculationTile extends StatelessWidget {
  const _CalculationTile({required this.calc, required this.onTap});

  final ProjectCalculation calc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPass = calc.status == 'PASS';
    final calcLabel = calc.calcType.replaceAll('_', ' ').toUpperCase();
    final dateStr = calc.createdAt != null
        ? '${calc.createdAt!.month}/${calc.createdAt!.day}/${calc.createdAt!.year}'
        : '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _detailCardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _detailCardBorder),
        ),
        child: Row(
          children: [
            Icon(
              isPass
                  ? Icons.check_circle
                  : (calc.status == 'FAIL' ? Icons.error : Icons.info),
              color: isPass
                  ? Colors.greenAccent
                  : (calc.status == 'FAIL'
                        ? AppColors.error
                        : Colors.orangeAccent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        calcLabel,
                        style: GoogleFonts.shareTechMono(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _buildCalcSummary(calc),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.picture_as_pdf,
              color: AppColors.electricOrange,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  String _buildCalcSummary(ProjectCalculation calc) {
    if (calc.calcType == 'motor') {
      final hp = calc.inputs['hp'] ?? '?';
      return '$hp HP Motor Circuit';
    } else if (calc.calcType == 'feeder') {
      final kva = calc.inputs['hp'] ?? '?'; // legacy field
      return '$kva kVA Feeder Circuit';
    } else if (calc.calcType == 'voltage_drop') {
      final load = calc.inputs['load_value'] ?? '?';
      final length = calc.inputs['length_value'] ?? '?';
      return 'VD: $load @ $length';
    }
    return 'Calculation result';
  }
}

class _DiagramScanTile extends StatelessWidget {
  const _DiagramScanTile({required this.scan});

  final DiagramScan scan;

  @override
  Widget build(BuildContext context) {
    final statusIcon = _iconForStatus(scan.status);
    final statusColor = _colorForStatus(scan.status);
    final label = scan.fileName ?? scan.status.name.toUpperCase();
    final completePct = (scan.completenessScore * 100).toStringAsFixed(0);

    return InkWell(
      onTap: () => _showDetail(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _detailCardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _detailCardBorder),
        ),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          scan.status.name.toUpperCase(),
                          style: TextStyle(color: statusColor, fontSize: 10),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        scan.status == ScanStatus.completed
                            ? '$completePct% complete'
                            : scan.missingFields.isNotEmpty
                            ? 'Missing: ${scan.missingFields.take(2).join(', ')}'
                            : 'Processing...',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white30),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF071524),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _DiagramScanDetailSheet(scan: scan),
    );
  }

  static IconData _iconForStatus(ScanStatus status) {
    switch (status) {
      case ScanStatus.completed:
        return Icons.check_circle;
      case ScanStatus.processing:
        return Icons.sync;
      case ScanStatus.failed:
        return Icons.error_outline;
      case ScanStatus.needsReview:
        return Icons.warning_amber_rounded;
      case ScanStatus.pending:
        return Icons.pending_actions;
    }
  }

  static Color _colorForStatus(ScanStatus status) {
    switch (status) {
      case ScanStatus.completed:
        return Colors.greenAccent;
      case ScanStatus.processing:
        return Colors.lightBlueAccent;
      case ScanStatus.failed:
        return Colors.redAccent;
      case ScanStatus.needsReview:
        return Colors.orangeAccent;
      case ScanStatus.pending:
        return Colors.orangeAccent;
    }
  }
}

class _DiagramScanDetailSheet extends StatefulWidget {
  const _DiagramScanDetailSheet({required this.scan});

  final DiagramScan scan;

  @override
  State<_DiagramScanDetailSheet> createState() =>
      _DiagramScanDetailSheetState();
}

class _DiagramScanDetailSheetState extends State<_DiagramScanDetailSheet> {
  late DiagramScan _scan;

  @override
  void initState() {
    super.initState();
    _scan = widget.scan;
  }

  @override
  Widget build(BuildContext context) {
    final scannedAt = _scan.createdAt;
    final completePct = (_scan.completenessScore * 100).round();
    final dateStr = scannedAt != null
        ? DateFormat.yMMMd().add_jm().format(scannedAt)
        : 'Unknown';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Blueprint Scan',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 18,
                      color: AppColors.electricOrange,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      debugPrint('Add Missing Data button pressed');
                      _openManualEntry(context);
                    },
                    icon: const Icon(Icons.playlist_add, size: 16),
                    label: const Text('Add Missing Data'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.electricOrange,
                      side: const BorderSide(color: AppColors.electricOrange),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
              if (_scan.fileName != null) ...[
                const SizedBox(height: 4),
                Text(
                  _scan.fileName!,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                dateStr,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatusChip(
                    label: 'Status',
                    status: _scan.status.name.toUpperCase(),
                  ),
                  _StatusChip(label: 'Completeness', value: '$completePct%'),
                ],
              ),
              if (_scan.note != null && _scan.note!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _detailCardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _detailCardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Note',
                        style: GoogleFonts.shareTechMono(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _scan.note!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_scan.entities.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Extracted Entities (${_scan.entities.length})',
                  style: GoogleFonts.shareTechMono(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                for (final entity in _scan.entities)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _detailCardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _detailCardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entity.type.toUpperCase(),
                              style: GoogleFonts.shareTechMono(
                                color: AppColors.electricCyan,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${(entity.confidence * 100).toStringAsFixed(0)}% conf',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        for (final attr in entity.attributes.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    attr.key,
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    '${attr.value}',
                                    style: GoogleFonts.shareTechMono(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (entity.calculations != null &&
                            entity.calculations!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.electricOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.electricOrange.withOpacity(
                                  0.3,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NEC CALCULATIONS',
                                  style: GoogleFonts.shareTechMono(
                                    color: AppColors.electricOrange,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final calc in entity.calculations!.entries)
                                  if (calc.value != null)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              _formatCalculationKey(calc.key),
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              '${calc.value}',
                                              style: GoogleFonts.shareTechMono(
                                                color: AppColors.electricOrange,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.right,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
              if (_scan.missingFields.isNotEmpty ||
                  _scan.manualFields.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Missing Fields',
                  style: GoogleFonts.shareTechMono(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _scan.missingFields
                      .map(
                        (f) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.redAccent.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            f,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final String? url = _scan.diagramUrl.isNotEmpty
                            ? _scan.diagramUrl
                            : _scan.thumbnailUrl;

                        if (url == null || url.isEmpty) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No diagram URL available for this scan.',
                              ),
                              backgroundColor: AppColors.error,
                            ),
                          );
                          return;
                        }

                        try {
                          final uri = Uri.parse(url);
                          final launched = await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );

                          if (!launched) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No application available to open the blueprint.',
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        } catch (e, stackTrace) {
                          debugPrint('Failed to open blueprint URL: $e');
                          debugPrint('Stack trace: $stackTrace');
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Could not open blueprint: $e'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('View'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.electricCyan,
                        side: const BorderSide(color: AppColors.electricCyan),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          debugPrint('Re-analyze button pressed');
                          debugPrint('Scan ID: ${_scan.id}');
                          debugPrint('Project ID: ${_scan.projectId}');
                          debugPrint('Diagram URL: ${_scan.diagramUrl}');
                          debugPrint('File Name: ${_scan.fileName}');

                          final provider = context.read<ProjectProvider>();
                          await provider.triggerDiagramParsing(
                            projectId: _scan.projectId,
                            scanId: _scan.id,
                          );
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Re-analyzing blueprint...'),
                              backgroundColor: AppColors.electricOrange,
                            ),
                          );
                        } catch (e, stackTrace) {
                          debugPrint('Re-analyze error: $e');
                          debugPrint('Stack trace: $stackTrace');
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Failed to re-analyze: $e'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Re-analyze'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.electricOrange,
                        side: const BorderSide(color: AppColors.electricOrange),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Delete Scan'),
                            content: const Text(
                              'Are you sure you want to delete this scan? This cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          final navigator = Navigator.of(context);
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await context
                                .read<ProjectProvider>()
                                .deleteDiagramScan(
                                  projectId: _scan.projectId,
                                  scanId: _scan.id,
                                  fileName: _scan.fileName,
                                );
                            navigator.pop();
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Diagram scan deleted.'),
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Failed to delete scan: $e'),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withOpacity(0.1),
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openManualEntry(BuildContext context) async {
    debugPrint('_openManualEntry called');
    try {
      // TODO: Implement manual entry dialog
      if (!mounted) {
        debugPrint('Widget not mounted, cannot show snackbar');
        return;
      }

      debugPrint('Showing snackbar...');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Manual entry coming soon...'),
          duration: Duration(seconds: 2),
          backgroundColor: AppColors.electricOrange,
        ),
      );
      debugPrint('Snackbar shown successfully');
    } catch (e, stackTrace) {
      debugPrint('Error in _openManualEntry: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  String _formatCalculationKey(String key) {
    const keyMap = {
      'breakerAmp': 'Breaker Size',
      'wireSizeAwg': 'Wire Size',
      'wireAmpacity': 'Wire Ampacity',
      'egcSizeAwg': 'Ground Wire',
      'conduitTradeSize': 'Conduit Size',
      'conduitFillPct': 'Conduit Fill',
      'voltageDropPercent': 'Voltage Drop',
      'lengthFt': 'Length',
      'voltageUsed': 'Voltage',
      'phaseUsed': 'Phase',
    };
    return keyMap[key] ?? key;
  }
}

class _ProjectScanButton extends StatelessWidget {
  const _ProjectScanButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload Blueprint'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricOrange.withOpacity(0.1),
          foregroundColor: AppColors.electricOrange,
          side: const BorderSide(color: AppColors.electricOrange),
        ),
      ),
    );
  }
}

class _BlueprintUploadSheet extends StatefulWidget {
  const _BlueprintUploadSheet({required this.project, this.onUploadComplete});

  final ProjectRecord project;
  final VoidCallback? onUploadComplete;

  @override
  State<_BlueprintUploadSheet> createState() => _BlueprintUploadSheetState();
}

class _BlueprintUploadSheetState extends State<_BlueprintUploadSheet> {
  Uint8List? _fileBytes;
  String? _fileName;
  int? _fileSize;
  final _noteController = TextEditingController();
  bool _isUploading = false;

  static const _allowedExtensions = [
    'png',
    'jpg',
    'jpeg',
    'gif',
    'bmp',
    'webp',
    'tiff',
    'tif',
    'pdf',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
      withData: true,
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.bytes != null) {
        setState(() {
          _fileBytes = file.bytes;
          _fileName = file.name;
          _fileSize = file.size;
        });
      }
    }
  }

  Future<void> _upload() async {
    if (_fileBytes == null || _fileName == null) return;

    setState(() => _isUploading = true);

    try {
      final provider = context.read<ProjectProvider>();
      await provider.uploadBlueprintData(
        projectId: widget.project.id,
        bytes: _fileBytes!,
        fileName: _fileName!,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop();
        widget.onUploadComplete?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Blueprint uploaded! AI processing started.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  String _readableSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: padding,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0B1A2A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Upload Blueprint',
              style: GoogleFonts.shareTechMono(
                fontSize: 20,
                color: AppColors.electricOrange,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Project: ${widget.project.name}',
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: _isUploading ? null : _pickFile,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _fileBytes != null
                        ? AppColors.electricOrange.withOpacity(0.4)
                        : Colors.white12,
                    width: _fileBytes != null ? 1.5 : 1,
                  ),
                ),
                child: _fileBytes != null
                    ? Column(
                        children: [
                          const Icon(
                            Icons.insert_drive_file,
                            color: AppColors.electricOrange,
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _fileName ?? 'File',
                            style: GoogleFonts.shareTechMono(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _readableSize(_fileSize ?? 0),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _isUploading ? null : _pickFile,
                            child: const Text('Change file'),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            color: Colors.white54,
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Tap to select a file',
                            style: GoogleFonts.shareTechMono(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'PNG, JPG, PDF, TIFF, BMP, WebP, GIF',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Note (optional)',
                labelStyle: const TextStyle(color: Colors.white54),
                hintText: 'e.g. Main panel unifilar',
                hintStyle: const TextStyle(color: Colors.white24),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.electricOrange),
                ),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isUploading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_fileBytes == null || _isUploading)
                        ? null
                        : _upload,
                    icon: _isUploading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload),
                    label: Text(_isUploading ? 'Uploading...' : 'Upload'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricOrange,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NextActionTile extends StatelessWidget {
  const _NextActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _detailCardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _detailCardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.electricOrange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ScanStepChip extends StatelessWidget {
  const _ScanStepChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _detailCardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _detailCardBorder),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}

class _ProjectTag extends StatelessWidget {
  const _ProjectTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final ProjectRecord project;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A3A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  project.name,
                  style: GoogleFonts.shareTechMono(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  _ProjectTag(text: '${project.calculationCount} calcs'),
                  const SizedBox(width: 8),
                  _ProjectTag(text: '${project.diagramCount} diagrams'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (project.code?.isNotEmpty ?? false)
            _buildDetailRow('Code', project.code!),
          if (project.location?.isNotEmpty ?? false)
            _buildDetailRow('Location', project.location!),
          _buildDetailRow(
            'Created',
            project.createdAt != null
                ? '${project.createdAt!.month}/${project.createdAt!.day}/${project.createdAt!.year}'
                : 'Pending sync',
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Center(
      child: Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.shareTechMono(
                fontSize: 18,
                color: AppColors.electricOrange,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricOrange,
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewProjectSheet extends StatefulWidget {
  const _NewProjectSheet();

  @override
  State<_NewProjectSheet> createState() => _NewProjectSheetState();
}

class _NewProjectSheetState extends State<_NewProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: padding,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF102131),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Project',
                style: GoogleFonts.shareTechMono(
                  fontSize: 20,
                  color: AppColors.electricOrange,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Project name *'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Project code / reference',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location / site'),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : () => _submit(context),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<ProjectProvider>();
    final project = await provider.createProject(
      name: _nameController.text,
      code: _codeController.text,
      location: _locationController.text,
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (project != null) {
      Navigator.of(context).pop(project);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to create project. Please try again.'),
        ),
      );
    }
  }
}
