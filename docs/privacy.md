# Privacy And Local-First Boundaries

CabinTogether is intended to support local-first native workflows where shared
state is explicit and inspectable.

This draft:

- uses synthetic or caller-provided values;
- does not require hosted model APIs;
- does not create accounts;
- does not send emails or submit forms;
- does not upload project files;
- does not include private Cabin app assets.

Future validator tooling should keep all inputs and outputs local unless a user
explicitly chooses to publish a report.

Known limitation: this draft does not yet include a full validator sanitization
pass. Any future validator export must remove hardcoded local paths and private
report artifacts before publication.
