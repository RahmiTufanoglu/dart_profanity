import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';

class const ApiSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'api',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'api-title'},
    [
      h2(id: 'api-title', [
        .text('API Reference'),
        a(href: '#api', classes: 'heading-anchor', attributes: {'aria-label': 'Link to API Reference'}, [
          .text('#'),
        ]),
      ]),
      div(id: 'api-profanity', classes: 'api-block', [
        h3([
          .text('Profanity'),
          span(classes: 'api-kind', [.text('class')]),
          a(href: '#api-profanity', classes: 'heading-anchor', attributes: {'aria-label': 'Link to Profanity'}, [
            .text('#'),
          ]),
        ]),
        code(classes: 'api-signature', [
          .text('class Profanity({List<String> languages = const [Language.en]})'),
        ]),
        p([
          .text('Detects and censors profanity across configurable language dictionaries.'),
        ]),
        div(classes: 'docs-table-wrap', [
          table(classes: 'docs-table', [
            thead([
              tr([
                th([.text('Member')]),
                th([.text('Type')]),
                th([.text('Default')]),
                th([.text('Description')]),
              ]),
            ]),
            tbody([
              tr([
                td([
                  code(classes: 'cell-code', [.text('Profanity({languages})')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('List<String>')]),
                ]),
                td([
                  code(classes: 'cell-default', [.text('const [Language.en]')]),
                ]),
                td([
                  .text('Builds a reusable filter. Deduplicates words and compiles the regex once; unknown codes are ignored.'),
                ]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('languages')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('List<String>')]),
                ]),
                td([
                  span(classes: 'cell-empty', [.text('—')]),
                ]),
                td([
                  .text('Unmodifiable list of language codes configured for this filter instance.'),
                ]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('containsProfanity(text)')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('bool')]),
                ]),
                td([
                  span(classes: 'cell-empty', [.text('—')]),
                ]),
                td([
                  .text('Returns true if text contains any term from the active dictionary (false for empty input).'),
                ]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('censor(text, {bleepType, censorType})')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('String')]),
                ]),
                td([
                  code(classes: 'cell-default', [.text('.asterisk, .full')]),
                ]),
                td([
                  .text('Masks all matched occurrences while preserving punctuation, casing, whitespace, and surrogate pairs.'),
                ]),
              ]),
            ]),
          ]),
        ]),
      ]),
      div(id: 'api-censor-type', classes: 'api-block', [
        h3([
          .text('CensorType'),
          span(classes: 'api-kind', [.text('enum')]),
          a(href: '#api-censor-type', classes: 'heading-anchor', attributes: {'aria-label': 'Link to CensorType'}, [
            .text('#'),
          ]),
        ]),
        p([.text('Defines how much of each matched profanity word is replaced.')]),
        div(classes: 'docs-table-wrap', [
          table(classes: 'docs-table', [
            thead([
              tr([
                th([.text('Value')]),
                th([.text('Description')]),
              ]),
            ]),
            tbody([
              tr([
                td([
                  code(classes: 'cell-code', [.text('full')]),
                ]),
                td([.text('Replaces the entire matched profanity word.')]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('firstLetter')]),
                ]),
                td([.text('Keeps the first character (UTF-16 surrogate-pair safe) and masks the remainder.')]),
              ]),
            ]),
          ]),
        ]),
        DocsCodeBlock(
          title: 'Example',
          language: 'dart',
          codeText: "filter.censor('Asshole', censorType: .firstLetter); // A******",
        ),
      ]),
      div(id: 'api-bleep-type', classes: 'api-block', [
        h3([
          .text('CensorBleepType'),
          span(classes: 'api-kind', [.text('enum')]),
          a(href: '#api-bleep-type', classes: 'heading-anchor', attributes: {'aria-label': 'Link to CensorBleepType'}, [
            .text('#'),
          ]),
        ]),
        p([.text('Available replacement strategies for masked characters.')]),
        div(classes: 'docs-table-wrap', [
          table(classes: 'docs-table', [
            thead([
              tr([
                th([.text('Member')]),
                th([.text('Signature / Type')]),
                th([.text('Description')]),
              ]),
            ]),
            tbody([
              tr([
                td([
                  code(classes: 'cell-code', [.text('asterisk')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('CensorBleepType')]),
                ]),
                td([.text('Replaces characters with asterisks (*).')]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('random')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('CensorBleepType')]),
                ]),
                td([.text('Replaces characters with pseudo-random letters.')]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('mask(length, {random})')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('String')]),
                ]),
                td([.text('Generates a standalone mask string; accepts an optional Random for deterministic tests.')]),
              ]),
            ]),
          ]),
        ]),
        DocsCodeBlock(
          title: 'Example',
          language: 'dart',
          codeText: 'CensorBleepType.random.mask(6); // e.g. kqpymd',
        ),
      ]),
      div(id: 'api-language', classes: 'api-block', [
        h3([
          .text('Language'),
          span(classes: 'api-kind', [.text('abstract final class')]),
          a(href: '#api-language', classes: 'heading-anchor', attributes: {'aria-label': 'Link to Language'}, [
            .text('#'),
          ]),
        ]),
        p([.text('Built-in ISO 639-1 language constants and dictionary lookup helpers.')]),
        div(classes: 'docs-table-wrap', [
          table(classes: 'docs-table', [
            thead([
              tr([
                th([.text('Member')]),
                th([.text('Type')]),
                th([.text('Description')]),
              ]),
            ]),
            tbody([
              tr([
                td([
                  code(classes: 'cell-code', [.text('en, de, es, fr, it, nl, pt, tr')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('static const String')]),
                ]),
                td([.text('ISO 639-1 language code constants for each built-in dictionary.')]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('codes')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('static const List<String>')]),
                ]),
                td([.text('List of all 8 supported language codes.')]),
              ]),
              tr([
                td([
                  code(classes: 'cell-code', [.text('wordsFor(languageCode)')]),
                ]),
                td([
                  code(classes: 'cell-type', [.text('List<String>')]),
                ]),
                td([.text('Returns the word list for a language code, or an empty list if unsupported.')]),
              ]),
            ]),
          ]),
        ]),
      ]),
    ],
  );
}
