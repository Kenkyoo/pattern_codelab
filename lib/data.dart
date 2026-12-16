import 'dart:convert';

class Document {
  final Map<String, Object?> _json;
  Document() : _json = jsonDecode(documentJson);

  (String, {DateTime modified}) get metadata {
    if (_json
        case {
          'metadata': {
            'title': String title,
            'modified': String localModified,
          },
        }) {
      return (title, modified: DateTime.parse(localModified));
    } else {
      throw const FormatException('Unexpected JSON');
    }
  }

  List<Block> getBlocks() {
    if (_json case {'blocks': List blocksJson}) {
      return [for (final blockJson in blocksJson) Block.fromJson(blockJson)];
    } else {
      throw const FormatException('Unexpected JSON format');
    }
  }
}

sealed class Block {
  Block();

  factory Block.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {'type': 'h1', 'text': String text} => HeaderBlock(text),
      {'type': 'p', 'text': String text} => ParagraphBlock(text),
      {'type': 'checkbox', 'text': String text, 'checked': bool checked} =>
        CheckboxBlock(text, checked),
      _ => throw const FormatException('Unexpected JSON format'),
    };
  }
}

class HeaderBlock extends Block {
  final String text;
  HeaderBlock(this.text);
}

class ParagraphBlock extends Block {
  final String text;
  ParagraphBlock(this.text);
}

class CheckboxBlock extends Block {
  final String text;
  final bool isChecked;
  CheckboxBlock(this.text, this.isChecked);
}


const documentJson = '''
{
  "metadata": {
    "title": "Project Atlas — Development Workspace",
    "modified": "2026-12-15"
  },
  "blocks": [
    {
      "type": "h1",
      "text": "Project Atlas"
    },
    {
      "type": "p",
      "text": "A personal knowledge management application designed to collect, organize and connect information from different sources. This document contains the project overview, development roadmap, technical decisions and current progress."
    },
    {
      "type": "h1",
      "text": "01. Project Overview"
    },
    {
      "type": "p",
      "text": "The main goal of Atlas is to provide a centralized space where users can store notes, technical documentation, code snippets and useful references. The application should remain lightweight, responsive and easy to navigate."
    },
    {
      "type": "p",
      "text": "Instead of relying on complex folder hierarchies, Atlas will use collections, tags and internal links to establish relationships between documents."
    },
    {
      "type": "h1",
      "text": "02. Core Features"
    },
    {
      "type": "p",
      "text": "The first release will focus on a small set of essential features. Additional functionality will be introduced gradually as the underlying architecture becomes more stable."
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Create and edit text documents"
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Organize documents into collections"
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Implement local JSON document parsing"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Add support for Markdown formatting"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Implement a global search system"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Add document tagging and filtering"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Implement automatic synchronization"
    },
    {
      "type": "h1",
      "text": "03. Technical Architecture"
    },
    {
      "type": "p",
      "text": "The application will follow a modular architecture, separating data models, business logic and presentation components."
    },
    {
      "type": "p",
      "text": "The initial implementation will use Flutter and Dart. Local persistence will be handled through a lightweight storage solution, while the interface will be built using reusable widgets."
    },
    {
      "type": "h1",
      "text": "04. Technology Stack"
    },
    {
      "type": "p",
      "text": "Frontend: Flutter  |  Programming language: Dart  |  Data format: JSON  |  Initial storage: Local filesystem  |  Version control: Git"
    },
    {
      "type": "h1",
      "text": "05. Development Roadmap"
    },
    {
      "type": "p",
      "text": "Phase 1 — Foundation: Establish the project structure, define document models and implement the JSON parsing system."
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Initialize Flutter project"
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Define the Document class"
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Implement polymorphic block parsing"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Create the document rendering interface"
    },
    {
      "type": "p",
      "text": "Phase 2 — User Experience: Build navigation, document previews, editing tools and interactive components."
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Design the main dashboard"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Create reusable document widgets"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Add loading and empty states"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Implement responsive layouts"
    },
    {
      "type": "p",
      "text": "Phase 3 — Advanced Features: Improve document management and introduce additional capabilities."
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Add Markdown support"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Implement document search"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Add export and import functionality"
    },
    {
      "type": "h1",
      "text": "06. Design Principles"
    },
    {
      "type": "p",
      "text": "Simplicity: Every interface element should have a clear purpose. Avoid unnecessary visual complexity and prioritize readability."
    },
    {
      "type": "p",
      "text": "Consistency: Reuse components, spacing rules, typography and colors throughout the application."
    },
    {
      "type": "p",
      "text": "Performance: Keep the application responsive, minimize unnecessary rebuilds and avoid expensive operations on the main rendering thread."
    },
    {
      "type": "p",
      "text": "Maintainability: Prefer small, independent components and clearly defined responsibilities."
    },
    {
      "type": "h1",
      "text": "07. Current Development Status"
    },
    {
      "type": "p",
      "text": "The project is currently in its foundation stage. The document structure and basic JSON parsing system are implemented. The next milestone is to connect the parsed data with the Flutter interface."
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "JSON structure defined"
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Metadata extraction implemented"
    },
    {
      "type": "checkbox",
      "checked": true,
      "text": "Block factory implemented"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Document renderer completed"
    },
    {
      "type": "checkbox",
      "checked": false,
      "text": "Unit tests implemented"
    },
    {
      "type": "h1",
      "text": "08. Future Improvements"
    },
    {
      "type": "p",
      "text": "Potential improvements include nested documents, rich text support, image attachments, code blocks with syntax highlighting, document version history and cloud synchronization."
    },
    {
      "type": "p",
      "text": "These features are intentionally excluded from the initial scope. The priority is to establish a reliable foundation before introducing additional complexity."
    },
    {
      "type": "h1",
      "text": "09. Final Notes"
    },
    {
      "type": "p",
      "text": "Atlas is an experimental project intended to explore Flutter development, structured data modeling and dynamic UI rendering. Its architecture should remain flexible enough to accommodate new block types and document structures without requiring major changes to the existing system."
    }
  ]
}
''';
