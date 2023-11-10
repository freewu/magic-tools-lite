<template>
	<view>
		<uni-card style="padding-top: 12rpx;">
			<uni-forms ref="baseForm" :model="data" labelWidth="60px">
				<uni-forms-item label="体重">
					<view class="uni-flex uni-row">
						<view class="flex-item">
							<uni-easyinput
								type="number"
								v-model="data.weight" placeholder="请输入体重" />
						</view>
						<view class="flex-item" s>
							<uni-data-picker 
								style="width: 100px;"
								v-model="data.weightUint" :localdata="weightUintList" 
								popup-title="选择体重单位" :clearIcon="false"/>
						</view>
					</view>	
				</uni-forms-item>
				
				<uni-forms-item label="身高">
					<view class="uni-flex uni-row">
						<view class="flex-item">
							<uni-easyinput
								type="number"
								v-model="data.length" placeholder="请输入身高" />
						</view>
						<view class="flex-item">
							<uni-data-picker 
								style="width: 100px;"
								v-model="data.lengthUint" :localdata="lengthUintList" 
								popup-title="选择身高单位" :clearIcon="false"/>
						</view>
					</view>	
				</uni-forms-item>

			</uni-forms>
		</uni-card>
	</view>
</template>

<script>
	import { lengthUintList, weightUintList } from "./data"
	import { getDefaultLengthUnit, getDefaultWeightUnit } from "./lib"
	
	export default {
		data() {
			return {
				// 表单数据
				data: {
					length: '', // 身高
					lengthUint: getDefaultLengthUnit(), // 身高单位
					weight: '', // 体重
					weightUint: getDefaultWeightUnit(), // 体重单位
				},
				lengthUintList: lengthUintList,
				weightUintList: weightUintList
			}
		},
		methods: {
			
		}
	}
</script>

<style>

</style>
