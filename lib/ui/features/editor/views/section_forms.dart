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
          onChanged: (v) => update(c.copyWith(fullName: v)),
        ),
        _Field(
          id: '${doc.id}_headline',
          label: 'Target Title / Headline',
          value: c.headline,
          onChanged: (v) => update(c.copyWith(headline: v)),
        ),
        _Field(
          id: '${doc.id}_email',
          label: 'Email',
          value: c.email,
          keyboardType: TextInputType.emailAddress,
          onChanged: (v) => update(c.copyWith(email: v)),
        ),
        _Field(
          id: '${doc.id}_phone',
          label: 'Phone',
          value: c.phone,
          keyboardType: TextInputType.phone,
          onChanged: (v) => update(c.copyWith(phone: v)),
        ),
        _Field(
          id: '${doc.id}_location',
          label: 'Location (City, State/Country)',
          value: c.location,
          onChanged: (v) => update(c.copyWith(location: v)),
        ),
        _Field(
          id: '${doc.id}_linkedin',
          label: 'LinkedIn',
          value: c.linkedin,
          onChanged: (v) => update(c.copyWith(linkedin: v)),
        ),
        _Field(
          id: '${doc.id}_github',
          label: 'GitHub',
          value: c.github,
          onChanged: (v) => update(c.copyWith(github: v)),
        ),
        _Field(
          id: '${doc.id}_website',
          label: 'Portfolio / Website',
          value: c.website,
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
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '${doc.summary.trim().length} chars (ideal: 180–450)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const Spacer(),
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
            title: doc.experience[i].role.isEmpty ? 'Role ${i + 1}' : '${doc.experience[i].role} · ${doc.experience[i].company}',
            onDelete: () => save([...doc.experience]..removeAt(i)),
            child: Column(
              children: [
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${doc.experience[i].id}_role',
                      label: 'Job Title',
                      value: doc.experience[i].role,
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
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(location: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.experience[i].id}_start',
                      label: 'Start (e.g. 2022-04)',
                      value: doc.experience[i].startDate,
                      onChanged: (v) {
                        final list = [...doc.experience];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.experience[i].id}_end',
                      label: 'End (e.g. 2024-09)',
                      value: doc.experience[i].endDate,
                      enabled: !doc.experience[i].isCurrent,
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
                const SizedBox(height: 8),
                BulletListEditor(
                  bullets: doc.experience[i].bullets,
                  viewModel: viewModel,
                  roleContext: '${doc.experience[i].role} at ${doc.experience[i].company}',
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
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(location: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_start',
                      label: 'Start (YYYY-MM)',
                      value: doc.education[i].startDate,
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.education[i].id}_end',
                      label: 'End (YYYY-MM)',
                      value: doc.education[i].endDate,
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
                      onChanged: (v) {
                        final list = [...doc.education];
                        list[i] = list[i].copyWith(gpa: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BulletListEditor(
                  label: 'Honors / Coursework',
                  bullets: doc.education[i].highlights,
                  viewModel: viewModel,
                  roleContext: doc.education[i].institution,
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
                  onChanged: (v) {
                    final list = [...doc.skills];
                    list[i] = list[i].copyWith(category: v);
                    save(list);
                  },
                ),
                const SizedBox(height: 8),
                _Field(
                  id: '${doc.skills[i].id}_items',
                  label: 'Skills (comma-separated)',
                  value: doc.skills[i].items.join(', '),
                  maxLines: 3,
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
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(link: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_start',
                      label: 'Start (YYYY-MM)',
                      value: doc.projects[i].startDate,
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.projects[i].id}_end',
                      label: 'End (YYYY-MM)',
                      value: doc.projects[i].endDate,
                      onChanged: (v) {
                        final list = [...doc.projects];
                        list[i] = list[i].copyWith(endDate: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BulletListEditor(
                  bullets: doc.projects[i].bullets,
                  viewModel: viewModel,
                  roleContext: doc.projects[i].name,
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
                      onChanged: (v) {
                        final list = [...doc.awards];
                        list[i] = list[i].copyWith(date: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Field(
                  id: '${doc.awards[i].id}_desc',
                  label: 'Description',
                  value: doc.awards[i].description,
                  maxLines: 2,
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
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: _Field(
                    id: '${doc.languages[i].id}_name',
                    label: 'Language',
                    value: doc.languages[i].name,
                    onChanged: (v) {
                      final list = [...doc.languages];
                      list[i] = list[i].copyWith(name: v);
                      save(list);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Field(
                    id: '${doc.languages[i].id}_prof',
                    label: 'Proficiency',
                    value: doc.languages[i].proficiency,
                    onChanged: (v) {
                      final list = [...doc.languages];
                      list[i] = list[i].copyWith(proficiency: v);
                      save(list);
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => save([...doc.languages]..removeAt(i)),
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
                      onChanged: (v) {
                        final list = [...doc.publications];
                        list[i] = list[i].copyWith(link: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Field(
                  id: '${doc.publications[i].id}_s',
                  label: 'Summary',
                  value: doc.publications[i].summary,
                  maxLines: 2,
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
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(role: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.volunteer[i].id}_s',
                      label: 'Start (YYYY-MM)',
                      value: doc.volunteer[i].startDate,
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(startDate: v);
                        save(list);
                      },
                    ),
                    _Field(
                      id: '${doc.volunteer[i].id}_e',
                      label: 'End (YYYY-MM)',
                      value: doc.volunteer[i].endDate,
                      onChanged: (v) {
                        final list = [...doc.volunteer];
                        list[i] = list[i].copyWith(endDate: v);
                        save(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BulletListEditor(
                  bullets: doc.volunteer[i].bullets,
                  viewModel: viewModel,
                  roleContext: doc.volunteer[i].role,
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
                _TwoColWrap(
                  children: [
                    _Field(
                      id: '${cs.items[i].id}_h',
                      label: 'Heading',
                      value: cs.items[i].heading,
                      onChanged: (v) {
                        final list = [...cs.items];
                        list[i] = list[i].copyWith(heading: v);
                        saveItems(list);
                      },
                    ),
                    _Field(
                      id: '${cs.items[i].id}_sh',
                      label: 'Subheading',
                      value: cs.items[i].subheading,
                      onChanged: (v) {
                        final list = [...cs.items];
                        list[i] = list[i].copyWith(subheading: v);
                        saveItems(list);
                      },
                    ),
                    _Field(
                      id: '${cs.items[i].id}_d',
                      label: 'Date',
                      value: cs.items[i].date,
                      onChanged: (v) {
                        final list = [...cs.items];
                        list[i] = list[i].copyWith(date: v);
                        saveItems(list);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BulletListEditor(
                  bullets: cs.items[i].bullets,
                  viewModel: viewModel,
                  roleContext: cs.items[i].heading,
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
            onPressed: () => saveItems([...cs.items, CustomSectionItem(id: SampleDataFactory.newId(), bullets: [''])]),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Entry'),
          ),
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
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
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
                tooltip: 'Delete entry',
                icon: Icon(Icons.delete_outline, size: 18, color: Theme.of(context).colorScheme.error),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 6),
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
  });

  final String id;
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: ValueKey(id),
      initialValue: value,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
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
