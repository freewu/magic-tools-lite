import { weightUnitList } from "./data";

const DefaultLengthUnitToken = "bmi-default-length-unit";
// 设置默认身高单位
export const setDefaultLengthUnit = (unit :String) => {
	uni.setStorageSync(DefaultLengthUnitToken,unit);
}
// 获取默认身高单位
export const getDefaultLengthUnit = () => {
	let unit = uni.getStorageSync(DefaultLengthUnitToken);
	if (!unit) return "cm";
	return unit;
}

const DefaultWeightUnitToken = "bmi-default-weight-unit";
// 设置默认体重单位
export const setDefaultWeightUnit = (unit :String) => {
	uni.setStorageSync(DefaultWeightUnitToken,unit);
}
// 获取默认体重单位
export const getDefaultWeightUnit = () => {
	let unit = uni.getStorageSync(DefaultWeightUnitToken);
	if (!unit) return "kg";
	return unit;
}

// 计算标准值 
export const calcStandardValue = (length :number,weightUnit :string) :Array<string> =>  {
	// 18.5-23.9 
	// 通过 bmi 反推体重
	let min = 18.5 * length * length;
	let max = 23.9 * length * length;
	
	// 需要把 kg 转换成对应的单位
	switch (weightUnit) {
		case 'kg': return [ min.toFixed(1), max.toFixed(1) ];
		case 'jin': return [ (min * 2).toFixed(1), (max * 2).toFixed(1) ];
		case 'lb': return [ (min / 0.45359237).toFixed(1), (max / 0.45359237).toFixed(1) ];
		default: return [ min.toFixed(1), max.toFixed(1) ];
	}
}

// 生成提示
export const genTips = (sv :Array<string>,weight :number,weightUnit :string) :string => {
	let min = parseFloat(sv[0]);
	let max = parseFloat(sv[1]);
	if (weight >= min && weight <= max) return "很好! 请继续保持";
	if (weight < min) return "需要增重 " + Math.abs(weight - min).toFixed(1) + " " + weightUnit + " 才能达标";
	if (weight > max) return "需要减重 " + Math.abs(max - weight).toFixed(1) + " " + weightUnit + " 才能达标";
	return "";
}