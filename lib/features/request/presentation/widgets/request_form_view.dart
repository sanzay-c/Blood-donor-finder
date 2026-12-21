import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/blood_group_grid.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/needed_by_preset.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_draft_validation.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/create_request_cubit.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/map_location_card.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/needed_by_selector.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_section_card.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/units_stepper.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/urgency_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RequestFormView extends StatefulWidget {
  const RequestFormView({
    required this.state,
    required this.onOpenMap,
    super.key,
  });

  final CreateRequestState state;
  final VoidCallback onOpenMap;

  @override
  State<RequestFormView> createState() => _RequestFormViewState();
}

class _RequestFormViewState extends State<RequestFormView> {
  late final TextEditingController _hospitalController;
  late final TextEditingController _noteController;
  final ScrollController _scrollController = ScrollController();
  final Map<RequestField, GlobalKey> _sectionKeys = {
    for (final field in RequestField.values) field: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _hospitalController = TextEditingController(
      text: widget.state.draft.hospitalName,
    );
    _noteController = TextEditingController(text: widget.state.draft.note);
  }

  @override
  void didUpdateWidget(covariant RequestFormView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_hospitalController.text != widget.state.draft.hospitalName &&
        !_hospitalController.selection.isValid) {
      _hospitalController.text = widget.state.draft.hospitalName;
    }
  }

  @override
  void dispose() {
    _hospitalController.dispose();
    _noteController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String? _errorText(RequestField field) {
    final code = widget.state.errorFor(field);
    return code == null ? null : ErrorCodeMapper.map(code, context.l10n);
  }

  Future<void> _pickCustomNeededBy() async {
    final cubit = context.read<CreateRequestCubit>();
    final now = DateTime.now();
    final initial =
        widget.state.draft.neededBy ??
        now.add(const Duration(hours: RequestConstants.withinHoursPreset));
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: now.add(RequestConstants.maximumAhead),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) {
      return;
    }
    cubit.setCustomNeededBy(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  Future<void> _review() async {
    await context.read<CreateRequestCubit>().review();
    if (!mounted) {
      return;
    }
    final field = context
        .read<CreateRequestCubit>()
        .state
        .validation
        .firstInvalidField;
    final key = field == null ? null : _sectionKeys[field];
    final target = key?.currentContext;
    if (target != null) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        alignment: 0.1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final cubit = context.read<CreateRequestCubit>();
    final draft = widget.state.draft;
    final noteWarning = draft.noteLooksSensitive;

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            children: [
              RequestSectionCard(
                key: _sectionKeys[RequestField.patientBloodGroup],
                title: l10n.requestBloodGroupLabel,
                icon: Icons.bloodtype_outlined,
                errorText: _errorText(RequestField.patientBloodGroup),
                child: BloodGroupGrid(
                  selected: draft.patientBloodGroup,
                  onSelected: cubit.setBloodGroup,
                ),
              ),
              SizedBox(height: 12.h),
              RequestSectionCard(
                key: _sectionKeys[RequestField.units],
                title: l10n.requestUnitsLabel,
                icon: Icons.format_list_numbered_rounded,
                errorText: _errorText(RequestField.units),
                child: UnitsStepper(
                  units: draft.units,
                  minUnits: RequestConstants.minUnits,
                  maxUnits: RequestConstants.maxUnits,
                  onChanged: cubit.setUnits,
                ),
              ),
              SizedBox(height: 12.h),
              RequestSectionCard(
                key: _sectionKeys[RequestField.hospitalName],
                title: l10n.requestHospitalLabel,
                icon: Icons.local_hospital_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _hospitalController,
                      keyboardType: TextInputType.streetAddress,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      maxLength: RequestConstants.hospitalNameMaxLength,
                      onChanged: cubit.setHospitalName,
                      decoration: InputDecoration(
                        hintText: l10n.requestHospitalHint,
                        errorText: _errorText(RequestField.hospitalName),
                        errorMaxLines: 3,
                        counterText: '',
                        prefixIcon: const Icon(Icons.search_rounded),
                      ),
                    ),
                    if (widget.state.recentHospitals.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        l10n.requestRecentHospitals,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          for (final hospital in widget.state.recentHospitals)
                            ActionChip(
                              label: Text(
                                hospital,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onPressed: () {
                                _hospitalController.text = hospital;
                                cubit.setHospitalName(hospital);
                              },
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              RequestSectionCard(
                key: _sectionKeys[RequestField.location],
                title: l10n.requestMapTitle,
                icon: Icons.map_outlined,
                errorText: _errorText(RequestField.location),
                child: MapLocationCard(
                  hasLocation: draft.hasLocation,
                  onTap: widget.onOpenMap,
                ),
              ),
              SizedBox(height: 12.h),
              RequestSectionCard(
                key: _sectionKeys[RequestField.neededBy],
                title: l10n.requestNeededByLabel,
                icon: Icons.schedule_rounded,
                errorText: _errorText(RequestField.neededBy),
                child: NeededBySelector(
                  selectedPreset: widget.state.selectedPreset,
                  neededBy: draft.neededBy,
                  onPresetSelected: cubit.selectNeededByPreset,
                  onPickCustom: _pickCustomNeededBy,
                ),
              ),
              SizedBox(height: 12.h),
              RequestSectionCard(
                key: _sectionKeys[RequestField.urgency],
                title: l10n.requestUrgencyLabel,
                icon: Icons.notifications_active_outlined,
                child: UrgencySelector(
                  selected: draft.urgency,
                  onSelected: cubit.setUrgency,
                ),
              ),
              SizedBox(height: 12.h),
              RequestSectionCard(
                key: _sectionKeys[RequestField.note],
                title: l10n.requestNoteLabel,
                icon: Icons.notes_rounded,
                errorText: _errorText(RequestField.note),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _noteController,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: RequestConstants.noteMaxLength,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                          RequestConstants.noteMaxLength,
                        ),
                      ],
                      onChanged: cubit.setNote,
                      decoration: InputDecoration(
                        hintText: l10n.requestNoteHint,
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (noteWarning)
                      Text(
                        l10n.requestNotePrivacyWarning,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _review,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(l10n.requestReviewButton),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
