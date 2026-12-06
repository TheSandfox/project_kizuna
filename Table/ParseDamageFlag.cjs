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
const SHEET_NAME = 'DamageFlag';
const OUTPUT_FILE = path.join(__dirname, 'GeneratedDamageFlag.j');

function isEmpty(value) {
    return value === null || value === undefined
        || (typeof value === 'string' && value.trim() === '');
}

function toCleanString(value) {
    return value === null || value === undefined ? '' : String(value).trim();
}

function escapeJassString(value) {
    return value.replace(/\\/g, '\\\\').replace(/"/g, '\\"');
}

function formatFourcc(value) {
    const raw = toCleanString(value);
    if (!raw) return '0';
    if (raw.startsWith("'") && raw.endsWith("'") && raw.length >= 2) {
        return raw;
    }
    return `'${raw}'`;
}

function formatValue(type, value) {
    if (isEmpty(value)) return null;

    const rawType = toCleanString(type).toLowerCase();
    const rawValue = toCleanString(value);

    if (/^ENUM_[A-Z0-9_]+$/.test(rawValue)) {
        return rawValue;
    }

    switch (rawType) {
        case 'fourcc':
            return formatFourcc(value);
        case 'string':
            return `"${escapeJassString(rawValue)}"`;
        case 'integer': {
            const parsed = Number.parseInt(rawValue, 10);
            if (Number.isNaN(parsed)) {
                throw new Error(`정수 값이 아닙니다: ${rawValue}`);
            }
            return String(parsed);
        }
        case 'real': {
            const parsed = Number(rawValue);
            if (Number.isNaN(parsed)) {
                throw new Error(`실수 값이 아닙니다: ${rawValue}`);
            }
            const formatted = String(parsed);
            return formatted.includes('.') ? formatted : `${formatted}.0`;
        }
        case 'boolean': {
            const normalized = rawValue.toLowerCase();
            if (normalized === 'true' || normalized === '1') return 'true';
            if (normalized === 'false' || normalized === '0') return 'false';
            throw new Error(`boolean 값이 아닙니다: ${rawValue}`);
        }
        case 'enum':
            return rawValue.startsWith('ENUM_') ? rawValue : `ENUM_${rawValue}`;
        default:
            return rawValue;
    }
}

function getSetterSuffix(type) {
    switch (toCleanString(type).toLowerCase()) {
        case 'fourcc':
        case 'integer':
        case 'enum':
            return 'Integer';
        case 'string':
            return 'String';
        case 'real':
            return 'Real';
        case 'boolean':
            return 'Boolean';
        default:
            return null;
    }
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
    const damageTagSize = headers.filter(header => toCleanString(header).startsWith('TAG')).length;
    const headerLines = ['globals'];
    for (let c = 0; c < colCount; c++) {
        const header = toCleanString(headers[c]);
        const type = toCleanString(types[c]).toLowerCase();
        if (!header || !type || type === 'ignore') {
            continue;
        }
        const index = c === 0 ? -2 : c === 1 ? -1 : c - 2;
        headerLines.push(`    constant integer ENUM_DAMAGE_FLAG_${header} = ${index}`);
    }
    headerLines.push(`    constant integer CONFIG_DAMAGE_TAG_SIZE = ${damageTagSize}`);
    headerLines.push('endglobals', '');

    const outputLines = [
        ...headerLines,
        'function InitDamageFlag takes nothing returns nothing',
    ];
    let callCount = 0;

    for (let r = 2; r < rows.length; r++) {
        const row = rows[r];
        if (isEmpty(row[0])) {
            break;
        }

        const id = formatValue(types[0], row[0]);
        if (id === null) {
            throw new Error(`데이터 ${r + 1}행의 ID가 비어 있습니다.`);
        }

        for (let c = 0; c < colCount; c++) {
            const header = toCleanString(headers[c]);
            const type = toCleanString(types[c]).toLowerCase();
            if (!header || !type || type === 'ignore') {
                continue;
            }

            const setterSuffix = getSetterSuffix(type);
            if (!setterSuffix) {
                throw new Error(`지원하지 않는 DamageFlag 타입입니다 (${header}: ${type}).`);
            }

            const value = formatValue(type, c < row.length ? row[c] : null);
            if (value === null) {
                continue;
            }

            outputLines.push(`\tcall DamageFlag.set${setterSuffix}(${id},ENUM_DAMAGE_FLAG_${header},${value})`);
            callCount++;
        }
    }

    outputLines.push('endfunction');
    fs.writeFileSync(OUTPUT_FILE, outputLines.join('\n') + '\n', 'utf8');
    console.log(`완료: ${callCount}개의 타입별 DamageFlag setter 호출을 '${OUTPUT_FILE}'에 생성했습니다.`);
}

main();
