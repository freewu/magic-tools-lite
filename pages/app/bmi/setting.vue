<template>
	<uni-card style="padding-top: 12rpx;" title="BMI 计算">
		<uni-forms ref="data" :model="data" labelWidth="100px">
			<uni-forms-item label="默认体重单位">
				<view class="flex-item">
					<uni-data-picker 
						@change="weightChange"
						v-model="data.weightUnit" :localdata="weightUnitList" 
						popup-title="选择体重单位" :clearIcon="false"/>
				</view>
			</uni-forms-item>
			
			<uni-forms-item label="默认身高单位">
				<view class="flex-item">
					<uni-data-picker 
						@change="lengthChange"
						v-model="data.lengthUnit" :localdata="lengthUnitList" 
						popup-title="选择身高单位" :clearIcon="false"/>
				</view>
			</uni-forms-item>
		</uni-forms>
	</uni-card>
</template>

<script>
	import { lengthUnitList, weightUnitList } from "./data"
	import { getDefaultLengthUnit, setDefaultLengthUnit, getDefaultWeightUnit, setDefaultWeightUnit } from "./lib"
	 
	export default {
		name: 'BMISetting',
		data() {
			return {
				// 表单数据
				data: {
					length: '', // 身高
					lengthUnit: getDefaultLengthUnit(), // 身高单位
					weight: '', // 体重
					weightUnit: getDefaultWeightUnit(), // 体重单位
				},
				lengthUnitList: lengthUnitList,
				weightUnitList: weightUnitList
			}
		},
		methods: {
			weightChange: (e) => {
				if(e.detail.value && e.detail.value.length == 1) {
					setDefaultWeightUnit(e.detail.value[0].value);
				}
			},
			lengthChange: (e) => {
				if(e.detail.value && e.detail.value.length == 1) {
					setDefaultLengthUnit(e.detail.value[0].value);
				}
			}
		}
	}
</script>

<style>

</style>