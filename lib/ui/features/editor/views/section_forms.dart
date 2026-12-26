import 'package:flutter/material.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../../domain/use_cases/sample_data.dart';
import '../../studio/view_models/studio_view_model.dart';
import 'bullet_list_editor.dart';

class ContactForm extends StatelessWidget {
  const ContactForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    final c = doc.contact;

    void update(ContactInfo next) => viewModel.updateActiveResume(doc.copyWith(contact: next));

    return _TwoColWrap(
      children: [
        _Field(
          id: '${doc.id}_name',
          label: 'Full Name',
          value: c.fullName,
          isVisible: c.isVisible('fullName'),
          onToggleVisible: () => update(c.toggleField('fullName')),
          onChanged: (v) => update(c.copyWith(fullName: v)),
        ),
        _Field(
          id: '${doc.id}_headline',
          label: 'Target Title / Headline',
          value: c.headline,
          isVisible: c.isVisible('headline'),
          onToggleVisible: () => update(c.toggleField('headline')),
          onChanged: (v) => update(c.copyWith(headline: v)),
        ),
        _Field(
          id: '${doc.id}_email',
          label: 'Email',
          value: c.email,
          keyboardType: TextInputType.emailAddress,
          isVisible: c.isVisible('email'),
          onToggleVisible: () => update(c.toggleField('email')),
          onChanged: (v) => update(c.copyWith(email: v)),
        ),
        _Field(
          id: '${doc.id}_phone',
          label: 'Phone',
          value: c.phone,
          keyboardType: TextInputType.phone,
          isVisible: c.isVisible('phone'),
          onToggleVisible: () => update(c.toggleField('phone')),
          onChanged: (v) => update(c.copyWith(phone: v)),
        ),
        _Field(
          id: '${doc.id}_location',
          label: 'Location (City, State/Country)',
          value: c.location,
          isVisible: c.isVisible('location'),
          onToggleVisible: () => update(c.toggleField('location')),
          onChanged: (v) => update(c.copyWith(location: v)),
        ),
        _Field(
          id: '${doc.id}_linkedin',
          label: 'LinkedIn',
          value: c.linkedin,
          isVisible: c.isVisible('linkedin'),
          onToggleVisible: () => update(c.toggleField('linkedin')),
          onChanged: (v) => update(c.copyWith(linkedin: v)),
        ),
        _Field(
          id: '${doc.id}_github',
          label: 'GitHub',
          value: c.github,
          isVisible: c.isVisible('github'),
          onToggleVisible: () => update(c.toggleField('github')),
          onChanged: (v) => update(c.copyWith(github: v)),
        ),
        _Field(
          id: '${doc.id}_website',
          label: 'Portfolio / Website',
          value: c.website,
          isVisible: c.isVisible('website'),
          onToggleVisible: () => update(c.toggleField('website')),
          onChanged: (v) => update(c.copyWith(website: v)),
        ),
      ],
    );
  }
}

class SummaryForm extends StatefulWidget {
  const SummaryForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<SummaryForm> createState() => _SummaryFormState();
}

class _SummaryFormState extends State<SummaryForm> {
  bool _generating = false;
  late TextEditingController _controller;
  late String _lastResumeId;

  @override
  void initState() {
    super.initState();
    _lastResumeId = widget.viewModel.activeResume.id;
    _controller = TextEditingController(text: widget.viewModel.activeResume.summary);
  }

  @override
  void didUpdateWidget(covariant SummaryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final doc = widget.viewModel.activeResume;
    if (doc.id != _lastResumeId) {
      _lastResumeId = doc.id;
      _controller.text = doc.summary;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (!widget.viewModel.aiSettings.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configure your API key in Settings → AI Writer first.')),
      );
      return;
    }
    setState(() => _generating = true);
    try {
      final summary = await widget.viewModel.aiService.generateSummary(
        widget.viewModel.aiSettings,
        widget.viewModel.activeResume,
      );
      if (!mounted) return;
      _controller.text = summary;
      widget.viewModel.updateActiveResume(widget.viewModel.activeResume.copyWith(summary: summary));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Summary generated!')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI error: $e')));
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.viewModel.activeResume;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: '2–3 crisp lines summarizing your experience, core strengths, and measurable impact.',
          ),
          onChanged: (v) => widget.viewModel.updateActiveResume(doc.copyWith(summary: v)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                '${doc.summary.trim().length} chars (ideal: 180–450)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: _generating ? null : _generate,
              icon: _generating
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome, size: 16),
              label: const Text('Draft with AI'),
            ),
          ],
        ),
      ],
    );
  }
}

class ExperienceForm extends StatelessWidget {
  const ExperienceForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<ExperienceItem> list) => viewModel.updateActiveResume(doc.copyWith(experience: list));

    return Column(
      children: [
        for (int i = 0; i < doc.experience.length; i++)
          _EntryBox(
            title: doc.experience[i].role.isEmpty
                ? 'Role ${i + 1}'
                : '${doc.experience[i].role}${doc.experience[i].company.isNotEmpty ? ' · ${doc.experience[i].company}' : ''}',
            onDelete: () => save([...doc.experience]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.experience[i].id}_role',
                      label: 'Job Title',
                      value: doc.experience[i].role,
                      isVisible: doc.experience[i].isVisible('role'),
                      onToggleVisible: () {
                        final list = [...doc.experience];
                        list[i] = list[i].toggleField('role');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(role: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.experience[i].id}_company',
                      label: 'Company',
                      value: doc.experience[i].company,
                      isVisible: doc.experience[i].isVisible('company'),
                      onToggleVisible: () {
                        final list = [...doc.experience];
                        list[i] = list[i].toggleField('company');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(company: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.experience[i].id}_loc',
                      label: 'Location',
                      value: doc.experience[i].location,
                      isVisible: doc.experience[i].isVisible('location'),
                      onToggleVisible: () {
                        final list = [...doc.experience];
                        list[i] = list[i].toggleField('location');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(location: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.experience[i].id}_start',
                      label: 'Start Date (e.g. 2022-04)',
                      value: doc.experience[i].startDate,
                      isVisible: doc.experience[i].isVisible('date'),
                      onToggleVisible: () {
                        final list = [...doc.experience];
                        list[i] = list[i].toggleField('date');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.experience[i].id}_end',
                      label: 'End Date (e.g. 2024-09)',
                      value: doc.experience[i].endDate,
                      enabled: !doc.experience[i].isCurrent,
                      isVisible: doc.experience[i].isVisible('date'),
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(endDate: v);
                        save(list);
                      },
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Current role'),
                      value: doc.experience[i].isCurrent,
                      onChanged: (checked) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(isCurrent: checked == true);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                BulletListEditor(
                  bullets: doc.experience[i].bullets,
                  viewModel: viewModel,
                  roleContext: '${doc.experience[i].role} at ${doc.experience[i].company}',
                  isVisible: doc.experience[i].isVisible('bullets'),
                  onToggleVisible: () {
                    final list = [...doc.experience];
                    list[i] = list[i].toggleField('bullets');
                    save(list);
                  },
                  onChanged: (bullets) {
                    final list = [...doc.experience];
                    list[i] = list[i].copyWith(bullets: bullets);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([
              ...doc.experience,
              ExperienceItem(id: SampleDataFactory.newId(), bullets: ['']),
            ]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Experience'),
          ),
        ),
      ],
    );
  }
}

class EducationForm extends StatelessWidget {
  const EducationForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<EducationItem> list) => viewModel.updateActiveResume(doc.copyWith(education: list));

    return Column(
      children: [
        for (int i = 0; i < doc.education.length; i++)
          _EntryBox(
            title: doc.education[i].institution.isEmpty ? 'Education ${i + 1}' : doc.education[i].institution,
            onDelete: () => save([...doc.education]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.education[i].id}_inst',
                      label: 'Institution',
                      value: doc.education[i].institution,
                      isVisible: doc.education[i].isVisible('institution'),
                      onToggleVisible: () {
                        final list = [...doc.education];
                        list[i] = list[i].toggleField('institution');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(institution: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_deg',
                      label: 'Degree (e.g. B.S.)',
                      value: doc.education[i].degree,
                      isVisible: doc.education[i].isVisible('degree'),
                      onToggleVisible: () {
                        final list = [...doc.education];
                        list[i] = list[i].toggleField('degree');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(degree: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_field',
                      label: 'Field of Study',
                      value: doc.education[i].field,
                      isVisible: doc.education[i].isVisible('degree'),
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(field: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_loc',
                      label: 'Location',
                      value: doc.education[i].location,
                      isVisible: doc.education[i].isVisible('location'),
                      onToggleVisible: () {
                        final list = [...doc.education];
                        list[i] = list[i].toggleField('location');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(location: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_start',
                      label: 'Start Date (YYYY-MM)',
                      value: doc.education[i].startDate,
                      isVisible: doc.education[i].isVisible('date'),
                      onToggleVisible: () {
                        final list = [...doc.education];
                        list[i] = list[i].toggleField('date');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_end',
                      label: 'End Date (YYYY-MM)',
                      value: doc.education[i].endDate,
                      isVisible: doc.education[i].isVisible('date'),
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(endDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_gpa',
                      label: 'GPA / Grade (optional)',
                      value: doc.education[i].gpa,
                      isVisible: doc.education[i].isVisible('gpa'),
                      onToggleVisible: () {
                        final list = [...doc.education];
                        list[i] = list[i].toggleField('gpa');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(gpa: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                BulletListEditor(
                  label: 'Honors / Coursework',
                  bullets: doc.education[i].highlights,
                  viewModel: viewModel,
                  roleContext: doc.education[i].institution,
                  isVisible: doc.education[i].isVisible('highlights'),
                  onToggleVisible: () {
                    final list = [...doc.education];
                    list[i] = list[i].toggleField('highlights');
                    save(list);
                  },
                  onChanged: (h) {
                    final list = [...doc.education];
                    list[i] = list[i].copyWith(highlights: h);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([...doc.education, EducationItem(id: SampleDataFactory.newId())]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Education'),
          ),
        ),
      ],
    );
  }
}

class SkillsForm extends StatelessWidget {
  const SkillsForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<SkillGroup> list) => viewModel.updateActiveResume(doc.copyWith(skills: list));

    return Column(
      children: [
        for (int i = 0; i < doc.skills.length; i++)
          _EntryBox(
            title: doc.skills[i].category.isEmpty ? 'Skill Group ${i + 1}' : doc.skills[i].category,
            onDelete: () => save([...doc.skills]..removeAt(i)),
            child: Column(
              children: [
                _Field(
                  id: '${doc.skills[i].id}_cat',
                  label: 'Category (e.g. Languages, Tools)',
                  value: doc.skills[i].category,
                  isVisible: doc.skills[i].isVisible('category'),
                  onToggleVisible: () {
                    final list = [...doc.skills];
                    list[i] = list[i].toggleField('category');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.skills];
                    list[i] = list[i].copyWith(category: v);
                    save(list);
                  },
                ),
                const SizedBox(height: 10),
                _Field(
                  id: '${doc.skills[i].id}_items',
                  label: 'Skills (comma-separated)',
                  value: doc.skills[i].items.join(', '),
                  maxLines: 3,
                  isVisible: doc.skills[i].isVisible('items'),
                  onToggleVisible: () {
                    final list = [...doc.skills];
                    list[i] = list[i].toggleField('items');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.skills];
                    list[i] = list[i].copyWith(
                      items: v.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                    );
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([...doc.skills, SkillGroup(id: SampleDataFactory.newId())]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Skill Category'),
          ),
        ),
      ],
    );
  }
}

class ProjectsForm extends StatelessWidget {
  const ProjectsForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<ProjectItem> list) => viewModel.updateActiveResume(doc.copyWith(projects: list));

    return Column(
      children: [
        for (int i = 0; i < doc.projects.length; i++)
          _EntryBox(
            title: doc.projects[i].name.isEmpty ? 'Project ${i + 1}' : doc.projects[i].name,
            onDelete: () => save([...doc.projects]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.projects[i].id}_name',
                      label: 'Project Name',
                      value: doc.projects[i].name,
                      isVisible: doc.projects[i].isVisible('name'),
                      onToggleVisible: () {
                        final list = [...doc.projects];
                        list[i] = list[i].toggleField('name');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(name: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_role',
                      label: 'Role',
                      value: doc.projects[i].role,
                      isVisible: doc.projects[i].isVisible('role'),
                      onToggleVisible: () {
                        final list = [...doc.projects];
                        list[i] = list[i].toggleField('role');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(role: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_tech',
                      label: 'Technologies',
                      value: doc.projects[i].technologies,
                      isVisible: doc.projects[i].isVisible('technologies'),
                      onToggleVisible: () {
                        final list = [...doc.projects];
                        list[i] = list[i].toggleField('technologies');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(technologies: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_link',
                      label: 'Link / Repo',
                      value: doc.projects[i].link,
                      isVisible: doc.projects[i].isVisible('link'),
                      onToggleVisible: () {
                        final list = [...doc.projects];
                        list[i] = list[i].toggleField('link');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(link: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_start',
                      label: 'Start Date (YYYY-MM)',
                      value: doc.projects[i].startDate,
                      isVisible: doc.projects[i].isVisible('date'),
                      onToggleVisible: () {
                        final list = [...doc.projects];
                        list[i] = list[i].toggleField('date');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_end',
                      label: 'End Date (YYYY-MM)',
                      value: doc.projects[i].endDate,
                      isVisible: doc.projects[i].isVisible('date'),
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(endDate: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                BulletListEditor(
                  bullets: doc.projects[i].bullets,
                  viewModel: viewModel,
                  roleContext: doc.projects[i].name,
                  isVisible: doc.projects[i].isVisible('bullets'),
                  onToggleVisible: () {
                    final list = [...doc.projects];
                    list[i] = list[i].toggleField('bullets');
                    save(list);
                  },
                  onChanged: (b) {
                    final list = [...doc.projects];
                    list[i] = list[i].copyWith(bullets: b);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([
              ...doc.projects,
              ProjectItem(id: SampleDataFactory.newId(), bullets: ['']),
            ]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Project'),
          ),
        ),
      ],
    );
  }
}

class CertificationsForm extends StatelessWidget {
  const CertificationsForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<CertificationItem> list) => viewModel.updateActiveResume(doc.copyWith(certifications: list));

    return Column(
      children: [
        for (int i = 0; i < doc.certifications.length; i++)
          _EntryBox(
            title: doc.certifications[i].name.isEmpty ? 'Certification ${i + 1}' : doc.certifications[i].name,
            onDelete: () => save([...doc.certifications]..removeAt(i)),
            child: _TwoColWrap(
              children: [
                _Field(
                  id: '${doc.certifications[i].id}_name',
                  label: 'Certification Name',
                  value: doc.certifications[i].name,
                  isVisible: doc.certifications[i].isVisible('name'),
                  onToggleVisible: () {
                    final list = [...doc.certifications];
                    list[i] = list[i].toggleField('name');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.certifications];
                    list[i] = list[i].copyWith(name: v);
                    save(list);
                  },
                ),
                _Field(
                  id: '${doc.certifications[i].id}_issuer',
                  label: 'Issuer',
                  value: doc.certifications[i].issuer,
                  isVisible: doc.certifications[i].isVisible('issuer'),
                  onToggleVisible: () {
                    final list = [...doc.certifications];
                    list[i] = list[i].toggleField('issuer');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.certifications];
                    list[i] = list[i].copyWith(issuer: v);
                    save(list);
                  },
                ),
                _Field(
                  id: '${doc.certifications[i].id}_date',
                  label: 'Date (YYYY-MM)',
                  value: doc.certifications[i].date,
                  isVisible: doc.certifications[i].isVisible('date'),
                  onToggleVisible: () {
                    final list = [...doc.certifications];
                    list[i] = list[i].toggleField('date');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.certifications];
                    list[i] = list[i].copyWith(date: v);
                    save(list);
                  },
                ),
                _Field(
                  id: '${doc.certifications[i].id}_cid',
                  label: 'Credential ID',
                  value: doc.certifications[i].credentialId,
                  isVisible: doc.certifications[i].isVisible('credentialId'),
                  onToggleVisible: () {
                    final list = [...doc.certifications];
                    list[i] = list[i].toggleField('credentialId');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.certifications];
                    list[i] = list[i].copyWith(credentialId: v);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([...doc.certifications, CertificationItem(id: SampleDataFactory.newId())]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Certification'),
          ),
        ),
      ],
    );
  }
}

class AwardsForm extends StatelessWidget {
  const AwardsForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<AwardItem> list) => viewModel.updateActiveResume(doc.copyWith(awards: list));

    return Column(
      children: [
        for (int i = 0; i < doc.awards.length; i++)
          _EntryBox(
            title: doc.awards[i].title.isEmpty ? 'Award ${i + 1}' : doc.awards[i].title,
            onDelete: () => save([...doc.awards]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.awards[i].id}_title',
                      label: 'Award Title',
                      value: doc.awards[i].title,
                      isVisible: doc.awards[i].isVisible('title'),
                      onToggleVisible: () {
                        final list = [...doc.awards];
                        list[i] = list[i].toggleField('title');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.awards];
                        list[i] = list[i].copyWith(title: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.awards[i].id}_issuer',
                      label: 'Issuer',
                      value: doc.awards[i].issuer,
                      isVisible: doc.awards[i].isVisible('issuer'),
                      onToggleVisible: () {
                        final list = [...doc.awards];
                        list[i] = list[i].toggleField('issuer');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.awards];
                        list[i] = list[i].copyWith(issuer: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.awards[i].id}_date',
                      label: 'Date (YYYY-MM)',
                      value: doc.awards[i].date,
                      isVisible: doc.awards[i].isVisible('date'),
                      onToggleVisible: () {
                        final list = [...doc.awards];
                        list[i] = list[i].toggleField('date');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.awards];
                        list[i] = list[i].copyWith(date: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Field(
                  id: '${doc.awards[i].id}_desc',
                  label: 'Description',
                  value: doc.awards[i].description,
                  maxLines: 2,
                  isVisible: doc.awards[i].isVisible('description'),
                  onToggleVisible: () {
                    final list = [...doc.awards];
                    list[i] = list[i].toggleField('description');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.awards];
                    list[i] = list[i].copyWith(description: v);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([...doc.awards, AwardItem(id: SampleDataFactory.newId())]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Award'),
          ),
        ),
      ],
    );
  }
}

class LanguagesForm extends StatelessWidget {
  const LanguagesForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<LanguageItem> list) => viewModel.updateActiveResume(doc.copyWith(languages: list));

    return Column(
      children: [
        for (int i = 0; i < doc.languages.length; i++)
          _EntryBox(
            title: doc.languages[i].name.isEmpty ? 'Language ${i + 1}' : doc.languages[i].name,
            onDelete: () => save([...doc.languages]..removeAt(i)),
            child: _TwoColWrap(
              children: [
                _Field(
                  id: '${doc.languages[i].id}_name',
                  label: 'Language',
                  value: doc.languages[i].name,
                  onChanged: (v) {
                    final list = [...doc.languages];
                    list[i] = list[i].copyWith(name: v);
                    save(list);
                  },
                ),
                _Field(
                  id: '${doc.languages[i].id}_prof',
                  label: 'Proficiency',
                  value: doc.languages[i].proficiency,
                  isVisible: doc.languages[i].isVisible('proficiency'),
                  onToggleVisible: () {
                    final list = [...doc.languages];
                    list[i] = list[i].toggleField('proficiency');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.languages];
                    list[i] = list[i].copyWith(proficiency: v);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([...doc.languages, LanguageItem(id: SampleDataFactory.newId())]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Language'),
          ),
        ),
      ],
    );
  }
}

class PublicationsForm extends StatelessWidget {
  const PublicationsForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<PublicationItem> list) => viewModel.updateActiveResume(doc.copyWith(publications: list));

    return Column(
      children: [
        for (int i = 0; i < doc.publications.length; i++)
          _EntryBox(
            title: doc.publications[i].title.isEmpty ? 'Publication ${i + 1}' : doc.publications[i].title,
            onDelete: () => save([...doc.publications]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.publications[i].id}_t',
                      label: 'Title',
                      value: doc.publications[i].title,
                      isVisible: doc.publications[i].isVisible('title'),
                      onToggleVisible: () {
                        final list = [...doc.publications];
                        list[i] = list[i].toggleField('title');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.publications];
                        list[i] = list[i].copyWith(title: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.publications[i].id}_pub',
                      label: 'Journal / Publisher',
                      value: doc.publications[i].publisher,
                      isVisible: doc.publications[i].isVisible('publisher'),
                      onToggleVisible: () {
                        final list = [...doc.publications];
                        list[i] = list[i].toggleField('publisher');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.publications];
                        list[i] = list[i].copyWith(publisher: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.publications[i].id}_d',
                      label: 'Date (YYYY-MM)',
                      value: doc.publications[i].date,
                      isVisible: doc.publications[i].isVisible('date'),
                      onToggleVisible: () {
                        final list = [...doc.publications];
                        list[i] = list[i].toggleField('date');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.publications];
                        list[i] = list[i].copyWith(date: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.publications[i].id}_l',
                      label: 'DOI / Link',
                      value: doc.publications[i].link,
                      isVisible: doc.publications[i].isVisible('link'),
                      onToggleVisible: () {
                        final list = [...doc.publications];
                        list[i] = list[i].toggleField('link');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.publications];
                        list[i] = list[i].copyWith(link: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Field(
                  id: '${doc.publications[i].id}_s',
                  label: 'Summary',
                  value: doc.publications[i].summary,
                  maxLines: 2,
                  isVisible: doc.publications[i].isVisible('summary'),
                  onToggleVisible: () {
                    final list = [...doc.publications];
                    list[i] = list[i].toggleField('summary');
                    save(list);
                  },
                  onChanged: (v) {
                    final list = [...doc.publications];
                    list[i] = list[i].copyWith(summary: v);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([...doc.publications, PublicationItem(id: SampleDataFactory.newId())]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Publication'),
          ),
        ),
      ],
    );
  }
}

class VolunteerForm extends StatelessWidget {
  const VolunteerForm({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    void save(List<VolunteerItem> list) => viewModel.updateActiveResume(doc.copyWith(volunteer: list));

    return Column(
      children: [
        for (int i = 0; i < doc.volunteer.length; i++)
          _EntryBox(
            title: doc.volunteer[i].organization.isEmpty ? 'Volunteer ${i + 1}' : doc.volunteer[i].organization,
            onDelete: () => save([...doc.volunteer]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.volunteer[i].id}_org',
                      label: 'Organization',
                      value: doc.volunteer[i].organization,
                      isVisible: doc.volunteer[i].isVisible('organization'),
                      onToggleVisible: () {
                        final list = [...doc.volunteer];
                        list[i] = list[i].toggleField('organization');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(organization: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.volunteer[i].id}_role',
                      label: 'Role',
                      value: doc.volunteer[i].role,
                      isVisible: doc.volunteer[i].isVisible('role'),
                      onToggleVisible: () {
                        final list = [...doc.volunteer];
                        list[i] = list[i].toggleField('role');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(role: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.volunteer[i].id}_loc',
                      label: 'Location',
                      value: doc.volunteer[i].location,
                      isVisible: doc.volunteer[i].isVisible('location'),
                      onToggleVisible: () {
                        final list = [...doc.volunteer];
                        list[i] = list[i].toggleField('location');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(location: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.volunteer[i].id}_s',
                      label: 'Start Date (YYYY-MM)',
                      value: doc.volunteer[i].startDate,
                      isVisible: doc.volunteer[i].isVisible('date'),
                      onToggleVisible: () {
                        final list = [...doc.volunteer];
                        list[i] = list[i].toggleField('date');
                        save(list);
                      },
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.volunteer[i].id}_e',
                      label: 'End Date (YYYY-MM)',
                      value: doc.volunteer[i].endDate,
                      isVisible: doc.volunteer[i].isVisible('date'),
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(endDate: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                BulletListEditor(
                  bullets: doc.volunteer[i].bullets,
                  viewModel: viewModel,
                  roleContext: doc.volunteer[i].role,
                  isVisible: doc.volunteer[i].isVisible('bullets'),
                  onToggleVisible: () {
                    final list = [...doc.volunteer];
                    list[i] = list[i].toggleField('bullets');
                    save(list);
                  },
                  onChanged: (b) {
                    final list = [...doc.volunteer];
                    list[i] = list[i].copyWith(bullets: b);
                    save(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => save([
              ...doc.volunteer,
              VolunteerItem(id: SampleDataFactory.newId(), bullets: ['']),
            ]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Volunteer Role'),
          ),
        ),
      ],
    );
  }
}

class CustomSectionForm extends StatelessWidget {
  const CustomSectionForm({super.key, required this.viewModel, required this.sectionId});
  final StudioViewModel viewModel;
  final String sectionId;

  @override
  Widget build(BuildContext context) {
    final doc = viewModel.activeResume;
    final cs = doc.findCustomSection(sectionId);
    if (cs == null) return const SizedBox.shrink();

    void saveItems(List<CustomSectionItem> nextItems) {
      final list = doc.customSections
          .map((c) => c.id == sectionId ? c.copyWith(items: nextItems) : c)
          .toList();
      viewModel.updateActiveResume(doc.copyWith(customSections: list));
    }

    return Column(
      children: [
        for (int i = 0; i < cs.items.length; i++)
          _EntryBox(
            title: cs.items[i].heading.isEmpty ? 'Entry ${i + 1}' : cs.items[i].heading,
            onDelete: () => saveItems([...cs.items]..removeAt(i)),
            child: Column(
              children: [
                _FieldVisibilityBar(
                  toggles: [
                    ('Heading', cs.items[i].isVisible('heading'), () {
                      final list = [...cs.items];
                      list[i] = list[i].toggleField('heading');
                      saveItems(list);
                    }),
                    ('Subheading', cs.items[i].isVisible('subheading'), () {
                      final list = [...cs.items];
                      list[i] = list[i].toggleField('subheading');
                      saveItems(list);
                    }),
                    ('Date', cs.items[i].isVisible('date'), () {
                      final list = [...cs.items];
                      list[i] = list[i].toggleField('date');
                      saveItems(list);
                    }),
                    ('Bullets', cs.items[i].isVisible('bullets'), () {
                      final list = [...cs.items];
                      list[i] = list[i].toggleField('bullets');
                      saveItems(list);
                    }),
                  ],
                ),
                const SizedBox(height: 10),
                _TwoColWrap(
                  children: [
                    if (cs.items[i].isVisible('heading'))
                      _Field(
                        id: '${cs.items[i].id}_h',
                        label: 'Heading',
                        value: cs.items[i].heading,
                        isVisible: true,
                        onToggleVisible: () {
                          final list = [...cs.items];
                          list[i] = list[i].toggleField('heading');
                          saveItems(list);
                        },
                        onChanged: (v) {
                          final list = [...cs.items];
                          list[i] = list[i].copyWith(heading: v);
                          saveItems(list);
                        },
                      ),
                    if (cs.items[i].isVisible('subheading'))
                      _Field(
                        id: '${cs.items[i].id}_sh',
                        label: 'Subheading',
                        value: cs.items[i].subheading,
                        isVisible: true,
                        onToggleVisible: () {
                          final list = [...cs.items];
                          list[i] = list[i].toggleField('subheading');
                          saveItems(list);
                        },
                        onChanged: (v) {
                          final list = [...cs.items];
                          list[i] = list[i].copyWith(subheading: v);
                          saveItems(list);
                        },
                      ),
                    if (cs.items[i].isVisible('date'))
                      _Field(
                        id: '${cs.items[i].id}_d',
                        label: 'Date',
                        value: cs.items[i].date,
                        isVisible: true,
                        onToggleVisible: () {
                          final list = [...cs.items];
                          list[i] = list[i].toggleField('date');
                          saveItems(list);
                        },
                        onChanged: (v) {
                          final list = [...cs.items];
                          list[i] = list[i].copyWith(date: v);
                          saveItems(list);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                BulletListEditor(
                  bullets: cs.items[i].bullets,
                  viewModel: viewModel,
                  roleContext: cs.items[i].heading,
                  isVisible: cs.items[i].isVisible('bullets'),
                  onToggleVisible: () {
                    final list = [...cs.items];
                    list[i] = list[i].toggleField('bullets');
                    saveItems(list);
                  },
                  onChanged: (b) {
                    final list = [...cs.items];
                    list[i] = list[i].copyWith(bullets: b);
                    saveItems(list);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () =>
                saveItems([...cs.items, CustomSectionItem(id: SampleDataFactory.newId(), bullets: [''])]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Entry'),
          ),
        ),
      ],
    );
  }
}

class _FieldVisibilityBar extends StatelessWidget {
  const _FieldVisibilityBar({required this.toggles});
  final List<(String, bool, VoidCallback)> toggles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final t in toggles)
          FilterChip(
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            label: Text(t.$1, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
            avatar: Icon(
              t.$2 ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              size: 14,
              color: t.$2 ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            ),
            selected: t.$2,
            onSelected: (_) => t.$3(),
          ),
      ],
    );
  }
}

class _EntryBox extends StatelessWidget {
  const _EntryBox({
    required this.title,
    required this.onDelete,
    required this.child,
  });

  final String title;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0C1220) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF233047) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(4),
                  minimumSize: const Size(30, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                tooltip: 'Delete entry',
                icon: Icon(Icons.delete_outline, size: 18, color: Theme.of(context).colorScheme.error),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.id,
    required this.label,
    required this.value,
    required this.onChanged,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
    this.isVisible = true,
    this.onToggleVisible,
  });

  final String id;
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;
  final bool isVisible;
  final VoidCallback? onToggleVisible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: isVisible ? 1.0 : 0.52,
      child: TextFormField(
        key: ValueKey(id),
        initialValue: value,
        enabled: enabled,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: TextStyle(
          decoration: isVisible ? null : TextDecoration.lineThrough,
        ),
        decoration: InputDecoration(
          labelText: isVisible ? label : '$label (Hidden)',
          suffixIcon: onToggleVisible == null
              ? null
              : IconButton(
                  tooltip: isVisible ? 'Hide $label in PDF/DOCX' : 'Show $label in PDF/DOCX',
                  icon: Icon(
                    isVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 18,
                    color: isVisible ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.primary,
                  ),
                  onPressed: onToggleVisible,
                ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _TwoColWrap extends StatelessWidget {
  const _TwoColWrap({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwo = constraints.maxWidth >= 460;
        final width = useTwo ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
