const path = require('path');
const childProcess = require('child_process');

try {
    const globalRoot = childProcess.execSync('npm root -g', { encoding: 'utf8' }).trim();
    module.paths.push(globalRoot);
} catch (e) {
    // ignore
}

const fs = require('fs');
const XLSX = require('xlsx');

const INPUT_FILE = path.join(__dirname, 'Master.xlsx');
const SHEET_NAME = 'BuffParams';
const OUTPUT_FILE = path.join(__dirname, 'GeneratedBuffParams.j');

function isEmpty(val) {
    if (val === null || val === undefined) return true;
    if (typeof val === 'string' && val.trim() === '') return true;
    return false;
}

function toCleanString(val) {
    if (val === null || val === undefined) return '';
    return String(val).trim();
}

function escapeJassString(str) {
    return str.replace(/\\/g, '\\\\').replace(/"/g, '\\"');
}

function formatRealLiteral(val) {
    const num = typeof val === 'number' ? val : Number(toCleanString(val));
    if (Number.isNaN(num)) {
        const raw = toCleanString(val);
        return raw.includes('.') ? raw : `${raw}.0`;
    }
    const str = String(num);
    return str.includes('.') ? str : `${str}.0`;
}

function formatBooleanLiteral(val) {
    if (typeof val === 'boolean') return val ? 'true' : 'false';
    const normalized = toCleanString(val).toLowerCase();
    return normalized === 'true' || normalized === '1' ? 'true' : 'false';
}

function formatFourccLiteral(val) {
    const raw = toCleanString(val);
    if (!raw) return '0';
    if (raw.startsWith("'") && raw.endsWith("'") && raw.length >= 2) {
        return raw;
    }
    return `'${raw}'`;
}

function formatIconPathLiteral(val) {
    const raw = toCleanString(val);
    if (!raw) return '""';
    const body = raw
        .replace(/^replaceabletextures[\\/]+commandbuttons[\\/]+/i, '')
        .replace(/\.blp$/i, '');
    return `"ReplaceableTextures\\\\CommandButtons\\\\${escapeJassString(body)}.blp"`;
}

function formatField(header, rawType, cellVal) {
    const varName = toCleanString(header);
    const type = toCleanString(rawType).toLowerCase();

    if (!varName || !type || type === 'ignore') {
        return null;
    }

    if (isEmpty(cellVal) && type !== 'abilitytag') {
        return null;
    }

    let jassType;
    let jassValue;

    switch (type) {
        case 'fourcc':
            jassType = 'integer';
            jassValue = isEmpty(cellVal) ? '0' : formatFourccLiteral(cellVal);
            break;
        case 'iconpath':
            jassType = 'string';
            jassValue = isEmpty(cellVal) ? '""' : formatIconPathLiteral(cellVal);
            break;
        case 'abilitytag': {
            jassType = 'integer';
            if (isEmpty(cellVal)) {
                jassValue = '-1';
            } else {
                const value = toCleanString(cellVal);
                jassValue = value.startsWith('ENUM_ABILITY_TAG_')
                    ? value
                    : `ENUM_ABILITY_TAG_${value}`;
            }
            break;
        }
        case 'enum': {
            jassType = 'integer';
            if (isEmpty(cellVal)) {
                jassValue = '0';
            } else {
                const value = toCleanString(cellVal);
                jassValue = value.startsWith('ENUM_') ? value : `ENUM_${value}`;
            }
            break;
        }
        case 'real':
            jassType = 'real';
            jassValue = formatRealLiteral(cellVal);
            break;
        case 'integer':
            jassType = 'integer';
            jassValue = String(parseInt(toCleanString(cellVal), 10));
            break;
        case 'boolean':
            jassType = 'boolean';
            jassValue = formatBooleanLiteral(cellVal);
            break;
        case 'string':
            jassType = 'string';
            jassValue = `"${escapeJassString(toCleanString(cellVal))}"`;
            break;
        default:
            jassType = toCleanString(rawType);
            jassValue = toCleanString(cellVal);
            break;
    }

    return `\tpublic constant ${jassType} ${varName} = ${jassValue}`;
}

function main() {
    if (!fs.existsSync(INPUT_FILE)) {
        console.error(`입력 파일을 찾을 수 없습니다: ${INPUT_FILE}`);
        process.exit(1);
    }

    const workbook = XLSX.readFile(INPUT_FILE);
    const worksheet = workbook.Sheets[SHEET_NAME];
    if (!worksheet) {
        console.error(`시트 '${SHEET_NAME}'을(를) 찾을 수 없습니다.`);
        process.exit(1);
    }

    const rows = XLSX.utils.sheet_to_json(worksheet, {
        header: 1,
        defval: null,
        raw: true,
    });

    if (rows.length < 3) {
        console.error('헤더(1~2행) 또는 데이터(3행 이상)가 충분하지 않습니다.');
        process.exit(1);
    }

    const headers = rows[0];
    const types = rows[1];
    const colCount = Math.max(headers.length, types.length);
    const headerLines = ['globals'];
    for (let c = 0; c < colCount; c++) {
        const headerName = toCleanString(headers[c]);
        const type = toCleanString(types[c]).toLowerCase();
        if (!headerName || !type || type === 'ignore') continue;
        headerLines.push(`    constant integer ENUM_BUFF_PARAM_${headerName} = ${c}`);
    }
    headerLines.push('endglobals', '');

    const blocks = [];

    for (let r = 2; r < rows.length; r++) {
        const row = rows[r];
        const id = row[0];
        if (isEmpty(id)) {
            break;
        }

        const lines = [
            `//! textmacro buffParam${toCleanString(id)}`,
            'globals',
        ];

        for (let c = 0; c < colCount; c++) {
            const formatted = formatField(headers[c], types[c], row[c]);
            if (formatted !== null) {
                lines.push(formatted);
            }
        }

        lines.push('endglobals', '//! endtextmacro');
        blocks.push(lines.join('\n'));
    }

    const outputContent = headerLines.join('\n')
        + (blocks.length > 0 ? `\n${blocks.join('\n\n')}\n` : '');
    fs.writeFileSync(OUTPUT_FILE, outputContent, 'utf8');
    console.log(`완료: 총 ${blocks.length}개의 buffParam 텍스트매크로를 '${OUTPUT_FILE}'에 생성했습니다.`);
}

main();
