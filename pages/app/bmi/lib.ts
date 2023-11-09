const DefaultLengthUnitToken = "bmi-default-length-unit";
// 设置默认身高单位
export const setDefaultLengthUnit = (unit :string) => {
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
export const setDefaultWeightUnit = (unit :string) => {
	uni.setStorageSync(DefaultWeightUnitToken,unit);
}
// 获取默认体重单位
export const getDefaultWeightUnit = () => {
	let unit = uni.getStorageSync(DefaultWeightUnitToken);
	if (!unit) return "kg";
	return unit;
}