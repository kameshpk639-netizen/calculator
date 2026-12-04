
const currentOperandElement = document.getElementById("currentOperand");
const previousOperandElement = document.getElementById("previousOperand");

const calculator = {
    current: "0",
    previous: "",
    operator: null,
    shouldReset: false
};

// Update calculator display
function updateDisplay() {
    currentOperandElement.textContent = calculator.current;

    previousOperandElement.textContent =
        calculator.previous +
        (calculator.operator ? " " + calculator.operator : "");
}

// Add number
function appendNumber(number) {
    if (calculator.shouldReset) {
        calculator.current = number;
        calculator.shouldReset = false;
    } else {
        if (calculator.current === "0") {
            calculator.current = number;
        } else {
            if (calculator.current.replace("-", "").length >= 15) return;
            calculator.current += number;
        }
    }

    updateDisplay();
}

// Decimal
function appendDecimal() {
    if (calculator.shouldReset) {
        calculator.current = "0";
        calculator.shouldReset = false;
    }

    if (!calculator.current.includes(".")) {
        calculator.current += ".";
    }

    updateDisplay();
}

// Select operator
function chooseOperator(operator) {
    if (calculator.operator && !calculator.shouldReset) {
        calculate();
    }

    calculator.previous = calculator.current;
    calculator.operator = operator;
    calculator.shouldReset = true;

    updateDisplay();
}

// Calculate
function calculate() {
    if (!calculator.operator || calculator.shouldReset) return;

    const previous = parseFloat(calculator.previous);
    const current = parseFloat(calculator.current);

    let result;

    switch (calculator.operator) {
        case "+":
            result = previous + current;
            break;

        case "-":
            result = previous - current;
            break;

        case "×":
            result = previous * current;
            break;

        case "÷":
            if (current === 0) {
                calculator.current = "Error";
                calculator.previous = "";
                calculator.operator = null;
                calculator.shouldReset = true;
                updateDisplay();
                return;
            }

            result = previous / current;
            break;

        default:
            return;
    }

    if (!Number.isFinite(result)) {
        calculator.current = "Error";
    } else {
        calculator.current = String(
            Number(result.toPrecision(12))
        );
    }

    calculator.previous = "";
    calculator.operator = null;
    calculator.shouldReset = true;

    updateDisplay();
}

// Clear all
function clearCalculator() {
    calculator.current = "0";
    calculator.previous = "";
    calculator.operator = null;
    calculator.shouldReset = false;

    updateDisplay();
}

// Delete last digit
function deleteNumber() {
    if (calculator.shouldReset) {
        calculator.current = "0";
        calculator.shouldReset = false;
    } else {
        calculator.current = calculator.current.slice(0, -1);

        if (
            calculator.current === "" ||
            calculator.current === "-"
        ) {
            calculator.current = "0";
        }
    }

    updateDisplay();
}

// Percentage
function percentage() {
    const value = parseFloat(calculator.current);

    calculator.current = String(value / 100);
    calculator.shouldReset = true;

    updateDisplay();
}

// Positive / negative
function toggleSign() {
    if (calculator.current === "0") return;

    calculator.current = calculator.current.startsWith("-")
        ? calculator.current.slice(1)
        : "-" + calculator.current;

    updateDisplay();
}

// Button events
document.querySelectorAll("[data-number]").forEach(button => {
    button.addEventListener("click", () => {
        if (calculator.current === "Error") clearCalculator();

        appendNumber(button.dataset.number);
    });
});

document.querySelectorAll("[data-operator]").forEach(button => {
    button.addEventListener("click", () => {
        if (calculator.current === "Error") return;

        chooseOperator(button.dataset.operator);
    });
});

document.querySelectorAll("[data-action]").forEach(button => {
    button.addEventListener("click", () => {
        const action = button.dataset.action;

        switch (action) {
            case "clear":
                clearCalculator();
                break;

            case "delete":
                if (calculator.current === "Error") {
                    clearCalculator();
                } else {
                    deleteNumber();
                }
                break;

            case "decimal":
                if (calculator.current === "Error") clearCalculator();
                appendDecimal();
                break;

            case "percent":
                if (calculator.current !== "Error") percentage();
                break;

            case "sign":
                if (calculator.current !== "Error") toggleSign();
                break;

            case "calculate":
                if (calculator.current !== "Error") calculate();
                break;
        }
    });
});

// Keyboard support
document.addEventListener("keydown", event => {
    const key = event.key;

    if (/^[0-9]$/.test(key)) {
        if (calculator.current === "Error") clearCalculator();
        appendNumber(key);
    }

    else if (key === ".") {
        if (calculator.current === "Error") clearCalculator();
        appendDecimal();
    }

    else if (key === "+") {
        if (calculator.current !== "Error") chooseOperator("+");
    }

    else if (key === "-") {
        if (calculator.current !== "Error") chooseOperator("-");
    }

    else if (key === "*") {
        if (calculator.current !== "Error") chooseOperator("×");
    }

    else if (key === "/") {
        event.preventDefault();
        if (calculator.current !== "Error") chooseOperator("÷");
    }

    else if (key === "Enter" || key === "=") {
        event.preventDefault();
        if (calculator.current !== "Error") calculate();
    }

    else if (key === "Backspace") {
        if (calculator.current === "Error") clearCalculator();
        else deleteNumber();
    }

    else if (key === "Escape") {
        clearCalculator();
    }

    else if (key === "%") {
        if (calculator.current !== "Error") percentage();
    }
});

// Theme toggle
const themeToggle = document.getElementById("themeToggle");

themeToggle.addEventListener("click", () => {
    document.body.classList.toggle("light");

    themeToggle.textContent =
        document.body.classList.contains("light") ? "☾" : "☀";
});

// Initial display
updateDisplay();
