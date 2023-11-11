<template>
	<view>
		<uni-card style="padding-top: 12rpx;">
			<uni-forms ref="baseForm" :model="data" labelWidth="60px">
				<uni-forms-item label="体重">
					<view class="uni-flex uni-row">
						<view class="flex-item">
							<uni-easyinput
								@input="inputWeight"
								maxlength="3" type="number"
								v-model="data.weight" placeholder="请输入体重" />
						</view>
						<view class="flex-item">
							<uni-data-picker 
								@change="changeWeightUnit"
								v-model="data.weightUnit" :localdata="weightUnitList" 
								popup-title="选择体重单位" :clearIcon="false"/>
						</view>
					</view>	
				</uni-forms-item>
				
				<uni-forms-item label="身高">
					<view class="uni-flex uni-row">
						<view class="flex-item">
							<uni-easyinput
								@input="inputLength"
								maxlength="4" type="number"
								v-model="data.length" placeholder="请输入身高" />
						</view>
						<view class="flex-item">
							<uni-data-picker 
								@change="changeLengthUnit"
								v-model="data.lengthUnit" :localdata="lengthUnitList" 
								popup-title="选择身高单位" :clearIcon="false"/>
						</view>
					</view>	
				</uni-forms-item>

			</uni-forms>
		</uni-card>
		<uni-card style="padding-top: 12rpx;" v-show="result > 0">
			<bmi-result  :result="result" />
			<view v-show="tips != ''" v-html="tips"></view>
		</uni-card>
	</view>
</template>

<script>
	import { lengthUnitList, weightUnitList } from "./data"
	import { getDefaultLengthUnit, getDefaultWeightUnit } from "./lib"
	import { calcStandardValue, genTips } from "./lib"
	import BmiResult from "./result.vue"
	
	export default {
		components : {
			BmiResult
		},
		data() {
			return {
				result: 0,
				tips: '',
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
			inputLength: function(e) {
				this.calcBMI(
					this.data.weight,
					this.data.weightUnit,
					e,
					this.data.lengthUnit
				);
			},
			inputWeight: function(e) {
				this.calcBMI(
					e,
					this.data.weightUnit,
					this.data.length,
					this.data.lengthUnit
				);
			},
			changeLengthUnit: function(e) {
				if(e.detail.value && e.detail.value.length == 1) {
					this.data.lengthUnit = e.detail.value[0].value;
					this.calcBMI(
						this.data.weight,
						this.data.weightUnit,
						this.data.length,
						e.detail.value[0].value
					);
				}
			},
			changeWeightUnit: function(e) {
				if(e.detail.value && e.detail.value.length == 1) {
					this.calcBMI(
						this.data.weight,
						e.detail.value[0].value,
						this.data.length,
						this.data.lengthUnit
					);
				}
			},
			calcBMI(weight,weightUnit,length,lengthUnit) {
				if(weight == '' || length == '') return 0;
				// BMI = 体重(kg）/身高(m^2)
				let w = parseFloat(weight);
				let l = parseFloat(length);
				// 处理体重 统一处理成 kg
				switch (weightUnit) {
					case 'kg': w = w; break;
					case 'jin': w = w / 2; break;
					case 'lb': w = w * 0.45359237; break; // 磅 => 公斤
					default: return;
				}
				// 处理身高 统一处理成 m
				switch (lengthUnit) {
					case 'm':  l = l; break;
					case 'cm': l = l / 100; break;
					case 'ft': l = l * 0.3048; break;// 英尺 => 米
					default: return;
				}
				if(w <= 0 || l <= 0) return ;

				let bmi = w / ( l * l);
				// 数值异常就不显示了
				if(bmi > 50 || bmi < 10) return ;
				this.result = bmi;
				
				// 计算合理值 18.5-23.9
				let sv = calcStandardValue(l,weightUnit);
				// 生成需要的数据 增重 / 保持 / 减重
				this.tips =  "身高: " + length + " " + lengthUnit + "<br/>" +
					   "标准的体重在 " + sv[0]+ " " + weightUnit +" - " + sv[1] + " " + weightUnit + " 之间<br/>"  +
					   genTips(sv,weight,weightUnit)
			},
			
		}
	}
</script>

<style lang="scss">

</style>
