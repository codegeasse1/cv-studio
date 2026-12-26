import 'package:uuid/uuid.dart';
import '../models/cover_letter_model.dart';
import '../models/resume_models.dart';

class SampleDataFactory {
  static const _uuid = Uuid();

  static String newId() => _uuid.v4();

  static ResumeDocument createSampleResume({String? id, String? title}) {
    return ResumeDocument(
      id: id ?? newId(),
      title: title ?? 'Senior Software Engineer — Sample',
      updatedAt: DateTime.now(),
      contact: const ContactInfo(
        fullName: 'Aarav Mehta',
        headline: 'Senior Full-Stack & Mobile Engineer',
        email: 'aarav.mehta@example.com',
        phone: '+1 (415) 555-0194',
        location: 'San Francisco, CA',
        linkedin: 'linkedin.com/in/aaravmehta',
        github: 'github.com/aaravmehta',
        website: 'aaravmehta.dev',
      ),
      summary:
          'Product-focused software engineer with 6+ years building scalable mobile and web platforms used by 2M+ monthly active users. Specialized in Flutter, TypeScript, and distributed APIs with a track record of cutting latency, accelerating release velocity, and mentoring cross-functional teams.',
      experience: [
        ExperienceItem(
          id: newId(),
          company: 'Northstar Labs',
          role: 'Senior Software Engineer',
          location: 'San Francisco, CA',
          startDate: '2022-04',
          isCurrent: true,
          bullets: [
            'Architected offline-first Flutter & GraphQL sync engine serving 1.4M active devices, reducing API errors by 42% and cold-start time by 38%.',
            'Led migration of legacy payment checkout to modular TypeScript microservices, improving conversion by 11% and supporting \$18M in annual volume.',
            'Mentored 5 engineers and introduced automated CI widget/integration testing, cutting regression bugs by 55% across bi-weekly releases.',
          ],
        ),
        ExperienceItem(
          id: newId(),
          company: 'Brightline Systems',
          role: 'Software Engineer',
          location: 'Seattle, WA',
          startDate: '2019-06',
          endDate: '2022-03',
          bullets: [
            'Built real-time analytics dashboard using React, PostgreSQL, and Redis, slashing p95 query latency from 1.8s to 210ms for 450+ enterprise clients.',
            'Automated multi-region deployments with Docker and GitHub Actions, reducing release turnaround from 3 hours to 14 minutes.',
            'Partnered with product designers to ship an accessible design system of 40+ reusable components adopted across 4 customer-facing apps.',
          ],
        ),
      ],
      education: [
        EducationItem(
          id: newId(),
          institution: 'University of Washington',
          degree: 'B.S.',
          field: 'Computer Science',
          location: 'Seattle, WA',
          startDate: '2015-09',
          endDate: '2019-05',
          gpa: '3.8 / 4.0',
          highlights: ['Dean’s List (6 quarters)', 'Teaching Assistant — Data Structures & Algorithms'],
        ),
      ],
      skills: [
        SkillGroup(
          id: newId(),
          category: 'Languages',
          items: ['Dart', 'TypeScript', 'JavaScript', 'Python', 'SQL', 'Kotlin'],
        ),
        SkillGroup(
          id: newId(),
          category: 'Frameworks & Mobile',
          items: ['Flutter', 'React', 'Next.js', 'Node.js', 'GraphQL', 'REST APIs'],
        ),
        SkillGroup(
          id: newId(),
          category: 'Cloud & Tools',
          items: ['AWS', 'Docker', 'PostgreSQL', 'Redis', 'GitHub Actions', 'CI/CD'],
        ),
      ],
      projects: [
        ProjectItem(
          id: newId(),
          name: 'ResumeParse CLI',
          role: 'Creator & Maintainer',
          technologies: 'Dart, PDF, NLP',
          link: 'github.com/aaravmehta/resumeparse',
          startDate: '2024-01',
          endDate: '2024-10',
          bullets: [
            'Developed an open-source ATS readability linter with 1,200+ GitHub stars analyzing keyword coverage and PDF text order.',
          ],
        ),
      ],
      certifications: [
        CertificationItem(
          id: newId(),
          name: 'AWS Certified Solutions Architect – Associate',
          issuer: 'Amazon Web Services',
          date: '2023-08',
          credentialId: 'AWS-SAA-482910',
        ),
      ],
      awards: [
        AwardItem(
          id: newId(),
          title: 'Engineering Excellence Award',
          issuer: 'Northstar Labs',
          date: '2024-02',
          description: 'Recognized for leading zero-downtime checkout platform rewrite.',
        ),
      ],
      languages: [
        LanguageItem(id: newId(), name: 'English', proficiency: 'Native / Bilingual'),
        LanguageItem(id: newId(), name: 'Hindi', proficiency: 'Fluent'),
      ],
      publications: [],
      volunteer: [],
      customSections: [],
      sectionOrder: defaultSectionOrder(),
      style: const ResumeStyle(templateId: 'modernMinimal'),
    );
  }

  static ResumeDocument createBlankResume({String? id, String? title}) {
    return ResumeDocument(
      id: id ?? newId(),
      title: title ?? 'New Resume',
      updatedAt: DateTime.now(),
      sectionOrder: defaultSectionOrder(),
      style: const ResumeStyle(templateId: 'classic'),
    );
  }

  static CoverLetterDocument createSampleCoverLetter({required String resumeId}) {
    final now = DateTime.now();
    final monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final today = '${monthNames[now.month - 1]} ${now.day}, ${now.year}';
    return CoverLetterDocument(
      id: newId(),
      resumeId: resumeId,
      title: 'Cover Letter — Northstar Application',
      date: today,
      recipientName: 'Hiring Team',
      recipientTitle: 'Engineering Leadership',
      companyName: 'Acme Product Studio',
      companyAddress: 'San Francisco, CA',
      salutation: 'Dear Hiring Team,',
      body:
          'I am excited to apply for the Senior Software Engineer role at Acme Product Studio. Over the past six years, I have focused on crafting fast, reliable cross-platform products that directly move customer and business metrics.\n\n'
          'At Northstar Labs, I architected an offline-first Flutter and GraphQL sync engine serving 1.4M monthly active devices, cutting API errors by 42% and improving cold-start performance by 38%. Previously at Brightline Systems, I helped scale real-time analytics dashboards for 450+ enterprise customers while reducing p95 query latency from 1.8 seconds to 210 milliseconds.\n\n'
          'I admire Acme’s commitment to thoughtful design and pragmatic engineering. I would welcome the opportunity to discuss how my experience in mobile architecture, full-stack performance, and mentoring can help your team ship its next chapter.',
      closing: 'Best regards,',
      updatedAt: now,
    );
  }
}
