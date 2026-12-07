import 'package:flutter/material.dart';

import '../../logic/input_validators.dart';
import '../../models/pack_question.dart';
import '../../models/question_pack.dart';
import '../../theme/app_spacing.dart';
import '../widgets/pack_question_editor.dart';
import '../widgets/page_body.dart';

class PackEditorScreen extends StatefulWidget {
  const PackEditorScreen({super.key, this.pack});

  final QuestionPack? pack;

  @override
  State<PackEditorScreen> createState() => _PackEditorScreenState();
}

class _PackEditorScreenState extends State<PackEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late final List<_QuestionDraft> _questions;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.pack?.title ?? '';
    final questions = widget.pack?.questions ?? [];
    _questions = questions.isEmpty
        ? [_QuestionDraft()]
        : questions
              .map((question) => _QuestionDraft(question: question))
              .toList();
  }

  void _addQuestion() {
    setState(() {
      _questions.add(_QuestionDraft());
    });
  }

  void _removeQuestion(_QuestionDraft question) {
    FocusScope.of(context).unfocus();
    setState(() {
      _questions.remove(question);
    });
    question.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pack saving is not available yet.')),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final question in _questions) {
      question.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pack == null ? 'Create pack' : 'Edit pack'),
      ),
      body: PageBody(
        isForm: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.of(context).small),
          child: Form(
            key: _formKey,
            child: Column(
              spacing: AppSpacing.of(context).medium,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Pack title'),
                  validator: InputValidators.validateRequiredText,
                ),
                for (var index = 0; index < _questions.length; index++)
                  PackQuestionEditor(
                    key: ValueKey(_questions[index]),
                    questionNumber: index + 1,
                    questionController: _questions[index].questionController,
                    optionControllers: _questions[index].optionControllers,
                    correctOption: _questions[index].correctOption,
                    onCorrectOptionChanged: (value) {
                      setState(() {
                        _questions[index].correctOption = value;
                      });
                    },
                    onRemove: _questions.length > 1
                        ? () => _removeQuestion(_questions[index])
                        : null,
                  ),
                OutlinedButton.icon(
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add),
                  label: const Text('Add question'),
                ),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save pack'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionDraft {
  _QuestionDraft({PackQuestion? question})
    : questionController = TextEditingController(text: question?.text ?? ''),
      optionControllers = List.generate(
        4,
        (index) => TextEditingController(text: question?.options[index] ?? ''),
      ),
      correctOption = question?.correctOption;

  final TextEditingController questionController;
  final List<TextEditingController> optionControllers;
  int? correctOption;

  void dispose() {
    questionController.dispose();
    for (final controller in optionControllers) {
      controller.dispose();
    }
  }
}
