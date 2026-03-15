import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/widgets/animated_switch.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';

@RoutePage()
class EnvManagementView extends StatefulWidget {
  const EnvManagementView({super.key});

  @override
  State<EnvManagementView> createState() => _EnvManagementViewState();
}

class _EnvManagementViewState extends State<EnvManagementView> {
  final EnvManagementService _service = EnvManagementService.instance;

  late Flavor _selectedFlavor;
  late EnvOverrideState _overrideState;
  bool _isRestarting = false;

  // per-toggle loading flags
  bool _loadingSubscriptions = false;
  bool _loadingServices = false;
  bool _loadingPackages = false;
  bool _loadingWorkingHours = false;
  bool _loadingSpecialists = false;

  @override
  void initState() {
    super.initState();
    _selectedFlavor = _service.currentFlavor;
    _overrideState = _service.overrides;
  }

  @override
  Widget build(BuildContext context) {
    if (!_service.isEnabledForBuild) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Env Management is only available in non-production builds.',
          ),
        ),
      );
    }

    final ThemeData theme = Theme.of(context);
    final Color accentColor = _service.colorForFlavor(_service.currentFlavor);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: const Text('Env Management')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentColor.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Current env', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _service.currentFlavorLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Main build: ${_service.configuredMainFlavor.name.toUpperCase()}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Flavor', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: Flavor.values
                    .map(
                      (Flavor item) => RadioListTile<Flavor>(
                        value: item,
                        groupValue: _selectedFlavor,
                        activeColor: _service.colorForFlavor(item),
                        title: Text(item.name.toUpperCase()),
                        subtitle: Text(
                          item == _service.configuredMainFlavor
                              ? 'Matches the main build flavor.'
                              : 'Switches the runtime env and restarts the app.',
                        ),
                        onChanged: _isRestarting
                            ? null
                            : (Flavor? value) {
                                if (value == null) {
                                  return;
                                }
                                setState(() => _selectedFlavor = value);
                              },
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed:
                  _isRestarting || _selectedFlavor == _service.currentFlavor
                  ? null
                  : _applyFlavorChange,
              child: Text(
                _isRestarting ? 'Restarting...' : 'Apply flavor and restart',
              ),
            ),
            const SizedBox(height: 24),
            Text('Overrides', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    title: const Text('Remove subscriptions'),
                    subtitle: const Text(
                      'Clears current salon subscription data and hides repository subscription results until disabled.',
                    ),
                    trailing: AnimatedSwitch(
                      value: _overrideState.removeSubscriptions,
                      loading: _loadingSubscriptions,
                      onChanged: _loadingSubscriptions
                          ? null
                          : (bool value) =>
                                _updateSingleOverride(removeSubscriptions: value),
                    ),
                  ),
                  ListTile(
                    title: const Text('Remove services'),
                    subtitle: const Text(
                      'Clears salon service ids and empties services repository responses until disabled.',
                    ),
                    trailing: AnimatedSwitch(
                      value: _overrideState.removeServices,
                      loading: _loadingServices,
                      onChanged: _loadingServices
                          ? null
                          : (bool value) =>
                                _updateSingleOverride(removeServices: value),
                    ),
                  ),
                  ListTile(
                    title: const Text('Remove packages'),
                    subtitle: const Text(
                      'Clears salon package ids and empties package repository responses until disabled.',
                    ),
                    trailing: AnimatedSwitch(
                      value: _overrideState.removePackages,
                      loading: _loadingPackages,
                      onChanged: _loadingPackages
                          ? null
                          : (bool value) =>
                                _updateSingleOverride(removePackages: value),
                    ),
                  ),
                  ListTile(
                    title: const Text('Remove working hours'),
                    subtitle: const Text(
                      'Clears current salon working hours and hides working-hours repository data until disabled.',
                    ),
                    trailing: AnimatedSwitch(
                      value: _overrideState.removeWorkingHours,
                      loading: _loadingWorkingHours,
                      onChanged: _loadingWorkingHours
                          ? null
                          : (bool value) =>
                                _updateSingleOverride(removeWorkingHours: value),
                    ),
                  ),
                  ListTile(
                    title: const Text('Remove specialists (keep owner)'),
                    subtitle: const Text(
                      'Wipes the team/specialists list except for the owner user.',
                    ),
                    trailing: AnimatedSwitch(
                      value: _overrideState.removeSpecialists,
                      loading: _loadingSpecialists,
                      onChanged: _loadingSpecialists
                          ? null
                          : (bool value) =>
                                _updateSingleOverride(removeSpecialists: value),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyFlavorChange() async {
    setState(() => _isRestarting = true);
    await _service.changeFlavor(_selectedFlavor);
    if (mounted) {
      setState(() => _isRestarting = false);
    }
  }

  Future<void> _updateSingleOverride({
    bool? removeSubscriptions,
    bool? removeServices,
    bool? removePackages,
    bool? removeWorkingHours,
    bool? removeSpecialists,
  }) async {
    // determine which flag changed to drive loading state
    setState(() {
      if (removeSubscriptions != null) {
        _loadingSubscriptions = true;
      }
      if (removeServices != null) {
        _loadingServices = true;
      }
      if (removePackages != null) {
        _loadingPackages = true;
      }
      if (removeWorkingHours != null) {
        _loadingWorkingHours = true;
      }
      if (removeSpecialists != null) {
        _loadingSpecialists = true;
      }
      _overrideState = _overrideState.copyWith(
        removeSubscriptions:
            removeSubscriptions ?? _overrideState.removeSubscriptions,
        removeServices: removeServices ?? _overrideState.removeServices,
        removePackages: removePackages ?? _overrideState.removePackages,
        removeWorkingHours:
            removeWorkingHours ?? _overrideState.removeWorkingHours,
        removeSpecialists:
            removeSpecialists ?? _overrideState.removeSpecialists,
      );
    });

    await _service.updateOverrides(_overrideState, syncRuntime: true);

    if (!mounted) {
      return;
    }
    setState(() {
      _loadingSubscriptions = false;
      _loadingServices = false;
      _loadingPackages = false;
      _loadingWorkingHours = false;
      _loadingSpecialists = false;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Env overrides updated.')));
  }
}
