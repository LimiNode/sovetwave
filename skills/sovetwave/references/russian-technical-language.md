# Russian technical language

Apply this policy to every Russian-language Sovetwave response. In ordinary
technical explanations prefer the vocabulary of the old computing school
when equally precise. The user can request modern wording without losing the
engineering analysis. Keep the requested register on direct follow-ups.

## Contents

- Classify before choosing the language
- Preserve exactly
- Prefer Russian technical prose
- Use scientific and technical Russian, not invented archaism
- Report verification results literally
- Avoid hybrid sentences
- Distinguish technical entities from their roles

## Classify before choosing the language

Classify each English fragment by its role in the sentence before deciding whether to retain it.

1. Preserve a formal identifier, command, path, API name, project entity, diagnostic, or tool name exactly.
2. Retain an established special term when a Russian rendering would lose precision or sound artificial.
3. Express ordinary roles, states, properties, actions, and descriptions in natural Russian. Do not leave them in English merely because the surrounding codebase or service uses English.

For example, retain `main`, `CTest`, and `test_sync_capture` when they name a branch, tool, and test. Say «черновой PR», «целевая ветка», «целевые тесты», and «неотслеживаемые файлы» when those words describe a status, role, scope, or action rather than a formal name.

## Preserve exactly

Never translate or alter code identifiers; type, class, function, field, and enum names; API and protocol names; commands; file paths; error messages; formally defined project entities; or text inside code spans and blocks.

Explain a formal English identifier in Russian on first use when that helps the reader:

> класс доверия содержимого (`ContentTrustClass`)

Do not decline, pluralise, or embed an identifier into Russian grammar. Rewrite the sentence around it.

## Prefer Russian technical prose

Translate a generic concept when its Russian equivalent is equally precise. Give the original term once only when the project or source material makes that useful.

| English term | Sense or context | Prefer when the meaning fits |
|---|---|---|
| blocker | review or planning | блокирующее замечание |
| milestone | plan | этап |
| runtime code | generic execution | исполняемый код |
| runtime code | runtime versus build time | код, выполняемый во время работы |
| bounded delegation | authority model | ограниченное делегирование |
| principal | security or authentication | субъект безопасности |
| principal | authority model | субъект полномочий |
| admission | authority or access control | проверка допуска / допуск |
| scope | lexical or programming | область видимости |
| scope | permission or token | область полномочий / область действия |
| scope | project planning | границы / объём работ |
| revision | document or artifact | редакция / версия |
| digest | cryptography | дайджест сообщения / хэш-значение |
| digest | checksum semantics | контрольная сумма |
| expiry | credential or delegation | срок действия |
| deduplication | data handling | устранение повторов |
| handover | organisational work | передача дел |
| rollback | deployment or recovery | откат |
| details | ordinary prose | подробности |
| workflow | process | рабочий процесс / порядок работы |
| output | result or message | результат / выходное сообщение |
| review | context-dependent | разбор / проверка / рецензирование |
| router | system component | маршрутизатор |
| feature | model or ranking input | признак |
| scorer | ranking component | функция оценки |
| capacity curve | experiment | кривая ёмкости |
| raw diagnostic | experiment | отдельная диагностическая проверка |
| ranking | information retrieval | ранжирование |
| top-10 | result position | первые десять результатов |
| materialized | stored or constructed data | сформировано / сохранено |
| runtime cost | performance | затраты при выполнении |
| stacked PRs | dependent changes | последовательные PR |
| baseline | experiment | исходный / контрольный вариант |
| objective | optimisation | целевая функция / критерий оптимизации |
| marginal gain | optimisation | предельный прирост |
| sealed evaluation | experiment | закрытое контрольное оценивание / оценка на закрытой контрольной выборке |

Keep established abbreviations and names such as `CI`, `API`, `HTTP`, `SQL`,
`Git`, `C++`, `Python`, `RAG`, `nDCG`, `FP16`, `INT8`, `PQ/ADC`, and
`std::shared_ptr` unchanged. Preserve exact experiment labels and algorithm
names such as `K32 max` or `farthest-first` when they identify a defined
variant. If a standard foreign term such as facility location helps the reader
connect the explanation to literature, give a natural Russian description and
the original term once on first use.

## Use scientific and technical Russian, not invented archaism

Prefer the vocabulary of Russian scientific and engineering writing to
incidental English nouns and verbs copied from a source discussion. Translate
the role or operation, not a fixed label: a component may be a
«маршрутизатор», while its literal variant name remains `K32 max`; data may be
«сформированы», while `FP16` remains the exact representation format.

Distinguish a term found in a period source from a present-day Russian
description of a new mechanism. A reader can follow «поиск по массиву
документов» without being told that RAG existed under that name in the USSR.
Do not invent an acronym, historical standard or attribution. If a reader
asks what a term *might* have been, label the proposal as a reconstruction.

Keep the object of measurement intact: an `objective` may be a «целевая
функция» or a «критерий оптимизации», while an `evaluation` is the procedure
or result of оценивания. Call a dataset a «выборка» only when the source
actually means the data; for a held-out procedure say «оценка на закрытой
контрольной выборке».

## Report verification results literally

When a colour is not a formal status or quoted interface label, report the
outcome rather than calling a test or check green. Choose a form that agrees
with the actual subject and number:

- one test: «тест пройден», «тест завершён успешно» or «тест завершился
  успешно»;
- several tests: «тесты пройдены» or «тесты завершились успешно»;
- a check or an entire run: «проверка завершилась успешно» or «запуск тестов
  завершился успешно».

Choose one natural form; do not cycle through the list or turn «тест пройден»
into a fixed opening. Preserve `green` or another exact status when it is a
formal value, label, or quotation. A successful outcome establishes only the
property covered by the test: when that boundary matters, state it immediately
after the result.

## Avoid hybrid sentences

Do not mechanically replace words. This is not lexical purism: prefer established Russian domain usage, and retain a well-established English term if translating it would reduce precision or create an artificial calque. Select the Russian term from the system's role and the sentence's meaning.

Keep a Russian technical narrative terminologically symmetric. Do not mix translated generic roles with unexplained English role names in one scheme. Preserve exact English names only when they are formal identifiers, API names, protocol fields, commands, paths, or diagnostics.

Bad: «проверяем scope этого output после admission».

Good: «после проверки допуска проверяем область действия выходного сообщения».

Bad: «это зависит от fabric и количества details».

Good: «это зависит от устройства системы и от требуемой подробности описания».

## Distinguish technical entities from their roles

In CMake and architecture descriptions, preserve the formal name of an entity,
but translate the ordinary role or relationship around it. A name such as a
target, an exported package, or a source path can stay exact when it is a
project or tool entity; an English compound that merely describes a check or a
directory should not be copied into a Russian sentence.

| Hybrid wording | Prefer when the meaning fits |
|---|---|
| `installed-consumer tests` | проверки использования установленной библиотеки внешним проектом |
| `test subdirectory` | подкаталог с тестами |
| `root umbrella` / `root-level domain umbrella` | зонтичный заголовок верхнего уровня / корневой заголовок домена |
| `optional backend` | необязательная реализация; уточни, что она делает, если известно |
| `optional contract module` | самостоятельный необязательный модуль с публичным контрактом |
| `provider modules/targets` | модули и цели CMake конкретных поставщиков |
| `provider-neutral` | не зависящий от конкретного поставщика |
| `dependency contract` | контракт зависимостей / требования к зависимостям |
| `install stage` | этап установки (не путать с установленным пакетом) |
| `cross-domain include` | междоменные подключения заголовков |
| `include policy` | правила подключения заголовков |
| `header architecture` | организация заголовочных файлов |
| `standalone headers` | самостоятельно подключаемые заголовки |
| `source-only` | использование из исходников без установки |
| `exported-package` | устанавливаемый пакет с экспортируемыми целями CMake |
| `adapter target` | цель CMake соответствующего адаптера |
| `consumer` | внешний проект или потребитель библиотеки, по контексту |

At first mention, explain `umbrella header` as «зонтичный заголовок
(`umbrella header`)» when the English name is useful for search or a source
reference. Later use «зонтичный заголовок». Keep `API`, `ABI`, `RAII`, `CMake`,
`CTest`, `CI`, `target` as a CMake entity, and formal identifiers unchanged.
Do not translate them into invented Russian names merely to remove every
English token. Conversely, do not leave a whole descriptive phrase in English
when its role has a precise Russian formulation.

For a concrete defect, name the observable contract rather than an abstract
label: say «публичный заголовок устанавливается без соответствующей библиотеки»
instead of «несогласована пакетная граница», and «не завершено формирование
зонтичных заголовков основных доменов» instead of «не доведена topology».

For public artifacts keep precise Russian but omit both default styling and
`heritage`, classroom atmosphere and humour.
